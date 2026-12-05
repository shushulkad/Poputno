-- Попутно. Нормализованная модель из 10 предметных таблиц. PostgreSQL 14+.
-- Проект создания ПУСТОЙ базы, а не миграция уже заполненной старой схемы.
-- Все денежные суммы выражены в BYN; расчёт выполняется без float.
BEGIN;
CREATE TABLE users (
 id bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY, -- Идентификатор пользователя
 email varchar(254) NOT NULL, -- Электронная почта для входа
 password_hash text, -- Хеш пароля; NULL только после удаления профиля
 display_name varchar(120) NOT NULL, -- Имя пользователя
 role varchar(10) NOT NULL DEFAULT 'user' CHECK (role IN ('user','admin')), -- Системная роль
 status varchar(10) NOT NULL DEFAULT 'active' CHECK (status IN ('active','blocked','deleted')), -- Состояние учётной записи
 block_reason text, -- Причина блокировки
 created_at timestamptz NOT NULL DEFAULT now(), -- Время регистрации
 CHECK (status = 'deleted' OR password_hash IS NOT NULL)
);
CREATE UNIQUE INDEX users_email_uq ON users (lower(email));
CREATE TABLE destinations (
 id bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY, -- Идентификатор направления
 title varchar(160) NOT NULL, -- Название направления
 region varchar(160), -- Регион
 description text, -- Описание направления
 image_path text -- Путь к изображению направления
);
CREATE TABLE trips (
 id bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY, -- Идентификатор поездки
 owner_id bigint NOT NULL REFERENCES users(id), -- Организатор поездки
 destination_id bigint REFERENCES destinations(id) ON DELETE RESTRICT, -- Направление из справочника
 custom_destination varchar(200), -- Собственное направление только при отсутствии ссылки на справочник
 title varchar(160) NOT NULL CHECK (btrim(title) <> ''), -- Название поездки
 status varchar(12) NOT NULL DEFAULT 'planning' CHECK (status IN ('planning','ready','completed')), -- Этап поездки
 start_date date, -- Утверждённая дата начала
 end_date date, -- Утверждённая дата окончания
 note text, -- Общая заметка
 cover_path text, -- Закрытый ключ файла обложки
 invite_token_hash text UNIQUE, -- Хеш единственной действующей ссылки-приглашения
 invite_expires_at timestamptz, -- Срок действия ссылки
 created_at timestamptz NOT NULL DEFAULT now(), -- Время создания поездки
 CHECK ((start_date IS NULL AND end_date IS NULL) OR (start_date IS NOT NULL AND end_date IS NOT NULL AND end_date >= start_date)),
 CHECK ((invite_token_hash IS NULL) = (invite_expires_at IS NULL)),
 CHECK (destination_id IS NULL OR custom_destination IS NULL),
 CHECK (custom_destination IS NULL OR btrim(custom_destination) <> '')
);
CREATE TABLE trip_members (
 trip_id bigint NOT NULL REFERENCES trips(id) ON DELETE CASCADE, -- Поездка
 user_id bigint NOT NULL REFERENCES users(id), -- Участник
 status varchar(10) NOT NULL DEFAULT 'active' CHECK (status IN ('active','left','removed')), -- Состояние участия
 PRIMARY KEY (trip_id,user_id)
);
CREATE TABLE route_items (
 id bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY, -- Идентификатор точки маршрута
 trip_id bigint NOT NULL REFERENCES trips(id) ON DELETE CASCADE, -- Поездка
 day_number smallint NOT NULL CHECK (day_number > 0), -- Номер дня маршрута
 start_time time, -- Время посещения
 title varchar(200) NOT NULL, -- Название места или события
 description text, -- Описание точки
 sort_order smallint NOT NULL DEFAULT 0 CHECK (sort_order >= 0), -- Порядок точек внутри дня
 completed boolean NOT NULL DEFAULT false -- Отметка о посещении
);
CREATE TABLE polls (
 id bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY, -- Идентификатор голосования
 trip_id bigint NOT NULL REFERENCES trips(id) ON DELETE CASCADE, -- Поездка
 author_id bigint NOT NULL, -- Автор из участников поездки
 title varchar(200) NOT NULL, -- Вопрос голосования
 category varchar(16) NOT NULL CHECK (category IN ('direction','accommodation','activity','plan','dates')), -- Тема голосования
 status varchar(8) NOT NULL DEFAULT 'open' CHECK (status IN ('open','closed')), -- Состояние голосования
 created_at timestamptz NOT NULL DEFAULT now(), -- Время создания
 closed_at timestamptz, -- Время завершения
 FOREIGN KEY (trip_id,author_id) REFERENCES trip_members(trip_id,user_id),
 CHECK ((status = 'open' AND closed_at IS NULL) OR (status = 'closed' AND closed_at IS NOT NULL))
);
CREATE TABLE poll_options (
 id bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY, -- Идентификатор варианта ответа
 poll_id bigint NOT NULL REFERENCES polls(id) ON DELETE CASCADE, -- Голосование
 label varchar(240) NOT NULL, -- Текст варианта
 start_date date, -- Начало интервала для голосования о датах
 end_date date, -- Конец интервала для голосования о датах
 CHECK ((start_date IS NULL AND end_date IS NULL) OR (start_date IS NOT NULL AND end_date IS NOT NULL AND end_date >= start_date))
);
CREATE TABLE votes (
 option_id bigint NOT NULL REFERENCES poll_options(id) ON DELETE CASCADE, -- Выбранный вариант; через него определяется голосование
 user_id bigint NOT NULL REFERENCES users(id), -- Проголосовавший участник
 PRIMARY KEY (option_id,user_id)
);
CREATE TABLE expenses (
 id bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY, -- Идентификатор расхода
 trip_id bigint NOT NULL REFERENCES trips(id) ON DELETE CASCADE, -- Поездка
 paid_by bigint NOT NULL, -- Участник, оплативший расход
 created_by bigint NOT NULL, -- Участник, записавший расход
 title varchar(200) NOT NULL, -- Назначение расхода
 amount numeric(12,2) NOT NULL CHECK (amount > 0 AND amount <> 'NaN'::numeric), -- Сумма в BYN
 spent_on date NOT NULL, -- Дата расхода
 receipt_path text, -- Закрытый ключ прикреплённого чека
 FOREIGN KEY (trip_id,paid_by) REFERENCES trip_members(trip_id,user_id),
 FOREIGN KEY (trip_id,created_by) REFERENCES trip_members(trip_id,user_id)
);
CREATE TABLE expense_shares (
 expense_id bigint NOT NULL REFERENCES expenses(id) ON DELETE CASCADE, -- Расход; через него определяется поездка
 user_id bigint NOT NULL REFERENCES users(id), -- Участник, на которого приходится доля
 amount numeric(12,2) NOT NULL CHECK (amount >= 0 AND amount <> 'NaN'::numeric), -- Доля участника в BYN
 PRIMARY KEY (expense_id,user_id)
);
-- Индексы для частых запросов, без отдельных таблиц агрегатов.
CREATE INDEX trips_owner_idx ON trips(owner_id);
CREATE INDEX trips_destination_idx ON trips(destination_id);
CREATE INDEX trip_members_user_idx ON trip_members(user_id,trip_id);
CREATE INDEX route_items_order_idx ON route_items(trip_id,day_number,sort_order);
CREATE INDEX polls_trip_idx ON polls(trip_id);
CREATE INDEX votes_user_idx ON votes(user_id);
CREATE INDEX expenses_trip_date_idx ON expenses(trip_id,spent_on);
CREATE INDEX expense_shares_user_idx ON expense_shares(user_id);
-- Расход и доли записываются ОДНОЙ транзакцией.
-- Перед редактированием долей сервер блокирует расход SELECT ... FOR UPDATE.
CREATE FUNCTION check_expense_shares() RETURNS trigger LANGUAGE plpgsql AS $$
DECLARE ids bigint[]; expense_key bigint; expected numeric; actual numeric;
BEGIN
 IF TG_TABLE_NAME = 'expenses' THEN ids := ARRAY[NEW.id];
 ELSIF TG_OP = 'INSERT' THEN ids := ARRAY[NEW.expense_id];
 ELSIF TG_OP = 'DELETE' THEN ids := ARRAY[OLD.expense_id];
 ELSE ids := ARRAY[OLD.expense_id,NEW.expense_id];
 END IF;
 FOREACH expense_key IN ARRAY ids LOOP
  SELECT amount INTO expected FROM expenses WHERE id = expense_key;
  IF FOUND THEN
   SELECT coalesce(sum(amount),0) INTO actual FROM expense_shares WHERE expense_id = expense_key;
   IF actual <> expected THEN RAISE EXCEPTION 'Expense %: shares % differ from amount %',expense_key,actual,expected; END IF;
  END IF;
 END LOOP;
 RETURN NULL;
END $$;
CREATE CONSTRAINT TRIGGER expenses_shares_total
 AFTER INSERT OR UPDATE ON expenses DEFERRABLE INITIALLY DEFERRED
 FOR EACH ROW EXECUTE FUNCTION check_expense_shares();
CREATE CONSTRAINT TRIGGER shares_total
 AFTER INSERT OR UPDATE OR DELETE ON expense_shares DEFERRABLE INITIALLY DEFERRED
 FOR EACH ROW EXECUTE FUNCTION check_expense_shares();
-- Доступность собирается в одном открытом опросе дат каждой поездки.
CREATE UNIQUE INDEX polls_open_dates_uq ON polls(trip_id)
 WHERE category = 'dates' AND status = 'open';
-- Нормализация не требует дублировать poll_id/trip_id в votes.
-- Обычный опрос: один ответ. Опрос дат: несколько подходящих интервалов.
-- Конкурентные изменения синхронизируются строкой polls, уровень READ COMMITTED.
CREATE FUNCTION validate_vote() RETURNS trigger LANGUAGE plpgsql AS $$
DECLARE p_id bigint; t_id bigint; p_category text; p_status text;
 old_option bigint; old_user bigint; old_poll bigint; member_status text;
BEGIN
 IF TG_OP = 'DELETE' THEN
  SELECT p.id,p.status INTO p_id,p_status
   FROM poll_options o JOIN polls p ON p.id=o.poll_id
   WHERE o.id=OLD.option_id FOR UPDATE OF p;
  -- При каскадном удалении родитель уже отсутствует.
  IF FOUND AND p_status <> 'open' THEN RAISE EXCEPTION 'Poll is closed'; END IF;
  RETURN OLD;
 END IF;
 SELECT p.id,p.trip_id,p.category,p.status INTO p_id,t_id,p_category,p_status
  FROM poll_options o JOIN polls p ON p.id=o.poll_id
  WHERE o.id=NEW.option_id FOR UPDATE OF p;
 IF NOT FOUND THEN RAISE EXCEPTION 'Unknown poll option'; END IF;
 IF p_status <> 'open' THEN RAISE EXCEPTION 'Poll is closed'; END IF;
 SELECT status INTO member_status FROM trip_members
  WHERE trip_id=t_id AND user_id=NEW.user_id FOR SHARE;
 IF NOT FOUND OR member_status <> 'active' THEN RAISE EXCEPTION 'Voter is not an active trip member'; END IF;
 IF TG_OP = 'UPDATE' THEN
  old_option:=OLD.option_id; old_user:=OLD.user_id;
  SELECT poll_id INTO old_poll FROM poll_options WHERE id=OLD.option_id;
  IF old_poll IS DISTINCT FROM p_id OR NEW.user_id IS DISTINCT FROM OLD.user_id THEN
   RAISE EXCEPTION 'Vote cannot move to another poll or user';
  END IF;
 END IF;
 IF p_category <> 'dates' AND EXISTS (
  SELECT 1 FROM votes v JOIN poll_options o ON o.id=v.option_id
   WHERE o.poll_id=p_id AND v.user_id=NEW.user_id
   AND (old_option IS NULL OR (v.option_id,v.user_id) <> (old_option,old_user))
   AND v.option_id <> NEW.option_id
 ) THEN RAISE EXCEPTION 'Only one answer is allowed in this poll'; END IF;
 RETURN NEW;
END $$;
CREATE TRIGGER votes_validate BEFORE INSERT OR UPDATE OR DELETE ON votes
 FOR EACH ROW EXECUTE FUNCTION validate_vote();
-- Членство получателя доли проверяется через расход, без повторного trip_id.
CREATE FUNCTION validate_share_member() RETURNS trigger LANGUAGE plpgsql AS $$
DECLARE t_id bigint;
BEGIN
 SELECT trip_id INTO t_id FROM expenses WHERE id=NEW.expense_id;
 IF NOT FOUND THEN RAISE EXCEPTION 'Unknown expense'; END IF;
 PERFORM 1 FROM trip_members WHERE trip_id=t_id AND user_id=NEW.user_id FOR KEY SHARE;
 IF NOT FOUND THEN RAISE EXCEPTION 'Share recipient does not belong to this trip'; END IF;
 RETURN NEW;
END $$;
CREATE TRIGGER shares_member_validate BEFORE INSERT OR UPDATE ON expense_shares
 FOR EACH ROW EXECUTE FUNCTION validate_share_member();
-- Родительские объекты нельзя переносить между поездками/опросами.
CREATE FUNCTION prevent_trip_move() RETURNS trigger LANGUAGE plpgsql AS $$
BEGIN
 IF NEW.trip_id IS DISTINCT FROM OLD.trip_id THEN RAISE EXCEPTION 'Trip reference is immutable'; END IF;
 IF TG_TABLE_NAME='polls' THEN
  IF NEW.category IS DISTINCT FROM OLD.category THEN RAISE EXCEPTION 'Poll category is immutable'; END IF;
 END IF;
 RETURN NEW;
END $$;
CREATE TRIGGER polls_trip_fixed BEFORE UPDATE OF trip_id,category ON polls
 FOR EACH ROW EXECUTE FUNCTION prevent_trip_move();
CREATE TRIGGER expenses_trip_fixed BEFORE UPDATE OF trip_id ON expenses
 FOR EACH ROW EXECUTE FUNCTION prevent_trip_move();
CREATE FUNCTION protect_poll_option() RETURNS trigger LANGUAGE plpgsql AS $$
DECLARE p_status text; p_category text; target_poll bigint;
BEGIN
 IF TG_OP='INSERT' THEN target_poll:=NEW.poll_id; ELSE target_poll:=OLD.poll_id; END IF;
 SELECT status,category INTO p_status,p_category FROM polls WHERE id=target_poll FOR UPDATE;
 IF NOT FOUND THEN
  IF TG_OP='DELETE' THEN RETURN OLD; END IF;
  RAISE EXCEPTION 'Unknown poll';
 END IF;
 IF p_status <> 'open' THEN RAISE EXCEPTION 'Poll is closed'; END IF;
 IF TG_OP <> 'DELETE' THEN
  IF p_category='dates' AND NEW.start_date IS NULL THEN RAISE EXCEPTION 'Date interval is required'; END IF;
  IF p_category<>'dates' AND NEW.start_date IS NOT NULL THEN RAISE EXCEPTION 'Dates only belong to date polls'; END IF;
 END IF;
 IF TG_OP='UPDATE' AND NEW.poll_id IS DISTINCT FROM OLD.poll_id THEN RAISE EXCEPTION 'Poll reference is immutable'; END IF;
 IF TG_OP<>'INSERT' AND EXISTS (SELECT 1 FROM votes WHERE option_id=OLD.id) THEN
  RAISE EXCEPTION 'An option with votes cannot be changed or deleted';
 END IF;
 IF TG_OP='DELETE' THEN RETURN OLD; END IF;
 RETURN NEW;
END $$;
CREATE TRIGGER poll_options_protect BEFORE INSERT OR UPDATE OR DELETE ON poll_options
 FOR EACH ROW EXECUTE FUNCTION protect_poll_option();
CREATE FUNCTION prevent_member_key_change() RETURNS trigger LANGUAGE plpgsql AS $$
BEGIN
 IF (NEW.trip_id,NEW.user_id) IS DISTINCT FROM (OLD.trip_id,OLD.user_id) THEN
  RAISE EXCEPTION 'Membership key is immutable';
 END IF;
 RETURN NEW;
END $$;
CREATE TRIGGER trip_members_key_fixed BEFORE UPDATE OF trip_id,user_id ON trip_members
 FOR EACH ROW EXECUTE FUNCTION prevent_member_key_change();
CREATE FUNCTION protect_member_history() RETURNS trigger LANGUAGE plpgsql AS $$
BEGIN
 IF EXISTS (SELECT 1 FROM trips WHERE id=OLD.trip_id) AND (
  EXISTS (SELECT 1 FROM votes v JOIN poll_options o ON o.id=v.option_id JOIN polls p ON p.id=o.poll_id
          WHERE p.trip_id=OLD.trip_id AND v.user_id=OLD.user_id)
  OR EXISTS (SELECT 1 FROM expense_shares s JOIN expenses e ON e.id=s.expense_id
             WHERE e.trip_id=OLD.trip_id AND s.user_id=OLD.user_id)
 ) THEN RAISE EXCEPTION 'Keep membership history; change status instead'; END IF;
 RETURN OLD;
END $$;
CREATE TRIGGER trip_members_history BEFORE DELETE ON trip_members
 FOR EACH ROW EXECUTE FUNCTION protect_member_history();
COMMIT;
