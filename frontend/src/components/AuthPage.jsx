import { useEffect, useRef, useState } from "react";
import { ArrowRight, Eye, EyeOff, ArrowUpRight, X } from "lucide-react";
import { api } from "../api";
import "./AuthPage.css";

export const AuthPage = ({
  isRegister,
  authenticate,
  connectionError,
  retry,
}) => {
  const [values, setValues] = useState({ name: "", email: "", password: "" });
  const [errors, setErrors] = useState({});
  const [visible, setVisible] = useState(false);
  const [capsLock, setCapsLock] = useState(false);
  const [message, setMessage] = useState("");
  const [pending, setPending] = useState(null);
  const [remember, setRemember] = useState(false);
  const [savedAccounts, setSavedAccounts] = useState([]);
  const [quickMessage, setQuickMessage] = useState("");
  const formRef = useRef(null);

  useEffect(() => {
    if (isRegister) return;
    const controller = new AbortController();
    api("/auth/saved-accounts", { signal: controller.signal })
      .then(setSavedAccounts)
      .catch(() => {}); // Вход с паролем доступен и при ошибке загрузки списка.
    return () => controller.abort();
  }, [isRegister]);

  const validate = (name, value) => {
    if (name === "name" && !value.trim())
      return "Укажите, как к вам обращаться.";
    if (name === "email") {
      if (!value.trim()) return "Введите электронную почту.";
      const input = formRef.current?.elements.namedItem("email");
      if (input?.validity.typeMismatch)
        return "Проверьте адрес: например, name@mail.ru.";
    }
    if (name === "password") {
      if (!value) return "Введите пароль.";
      if (isRegister && value.length < 8) return "Нужно не менее 8 символов.";
    }
    return "";
  };

  const change = (event) => {
    const { name, value } = event.target;
    setValues((previous) => ({ ...previous, [name]: value }));
    setMessage("");
    if (errors[name]) setErrors((previous) => ({ ...previous, [name]: "" }));
  };

  const blur = (event) => {
    const { name, value } = event.target;
    setErrors((previous) => ({ ...previous, [name]: validate(name, value) }));
    if (name === "password") setCapsLock(false);
  };

  const submit = async (event) => {
    event.preventDefault();
    if (pending) return;
    const names = isRegister
      ? ["name", "email", "password"]
      : ["email", "password"];
    const nextErrors = Object.fromEntries(
      names.map((name) => [name, validate(name, values[name])]),
    );
    setErrors(nextErrors);
    const invalidName = names.find((name) => nextErrors[name]);
    if (invalidName) {
      formRef.current.elements.namedItem(invalidName).focus();
      return;
    }
    setPending("password");
    setMessage("");
    setQuickMessage("");
    try {
      const body = isRegister
        ? values
        : { email: values.email, password: values.password, remember };
      await authenticate(isRegister ? "register" : "login", body);
    } catch (error) {
      setMessage(error.message);
    } finally {
      setPending(null);
    }
  };

  const actOnSavedAccount = async (userId, forget = false) => {
    if (pending) return;
    setPending("saved");
    setMessage("");
    setQuickMessage("");
    try {
      if (forget) {
        await api("/auth/saved-accounts/" + userId, { method: "DELETE" });
        setSavedAccounts((accounts) =>
          accounts.filter((account) => account.id !== userId),
        );
      } else {
        await authenticate("quick-login", { userId });
      }
    } catch (error) {
      if (!forget && error.status === 401)
        setSavedAccounts((accounts) =>
          accounts.filter((account) => account.id !== userId),
        );
      setQuickMessage(error.message);
    } finally {
      setPending(null);
    }
  };

  return (
    <main className="auth-page">
      <aside className="auth-story" aria-label="О Попутно">
        <a className="auth-brand" href="#/login" aria-label="Попутно — вход">
          Попутно<span aria-hidden="true">↝</span>
        </a>
        <div className="auth-story-content">
          <p className="auth-eyebrow">СВОИ ЛЮДИ. НОВЫЕ МЕСТА.</p>
          <h2>
            Главное - <br />с кем. <br />
            <em>А куда - решим.</em>
          </h2>
          <p className="auth-story-description">
            Соберите компанию, придумайте маршрут
            <br className="auth-desktop-break" /> и оставьте место для
            случайностей.
          </p>
          <svg
            className="auth-route-sketch"
            viewBox="0 0 470 145"
            fill="none"
            aria-hidden="true"
          >
            <path
              d="M25 108C86 109 95 31 160 39C225 47 190 126 261 113C319 102 319 36 400 37"
              stroke="currentColor"
              strokeWidth="1.5"
              strokeDasharray="5 6"
            />
            <circle cx="25" cy="108" r="5" fill="currentColor" />
            <circle cx="261" cy="113" r="4" fill="currentColor" />
            <path
              d="M400 37C400 20 425 20 425 37C425 46 412 59 412 59S400 46 400 37Z"
              stroke="currentColor"
              strokeWidth="1.8"
            />
            <circle
              cx="412.5"
              cy="36"
              r="4"
              stroke="currentColor"
              strokeWidth="1.5"
            />
            <path
              d="M110 24L119 7L130 24M115 16H125"
              stroke="currentColor"
              strokeWidth="1.5"
              strokeLinecap="round"
            />
            <text x="12" y="138">
              собрались
            </text>
            <text x="352" y="87">
              и поехали
            </text>
          </svg>
        </div>
        <div className="auth-story-footer">
          <span>ПЛАНИРУЕМ ВМЕСТЕ</span>
          <span>Вспоминаем долго.</span>
        </div>
      </aside>

      <section className="auth-main" aria-labelledby="auth-title">
        <nav className="auth-topnav" aria-label="Вход и регистрация">
          <span>{isRegister ? "Уже с нами?" : "Ещё нет аккаунта?"}</span>
          <a href={isRegister ? "#/login" : "#/register"}>
            {isRegister ? "Войти" : "Зарегистрироваться"}
            <ArrowUpRight size={14} />
          </a>
        </nav>
        <div className="auth-form-wrap">
          <h1 id="auth-title">
            {isRegister ? (
              <>
                Регистрация<span>.</span>
              </>
            ) : (
              <>
                Вход<span>.</span>
              </>
            )}
          </h1>
          <p className="auth-intro">
            {isRegister
              ? "Создайте аккаунт, чтобы планировать поездки со своими."
              : "Войдите, чтобы продолжить планировать вместе."}
          </p>
          {connectionError && (
            <p className="auth-field-error" role="alert">
              {connectionError}{" "}
              <button className="btn-link-action" type="button" onClick={retry}>
                Повторить
              </button>
            </p>
          )}

          {!isRegister && (savedAccounts.length > 0 || quickMessage) && (
            <section
              className="auth-saved"
              aria-labelledby="auth-saved-title"
              aria-busy={pending === "saved"}
            >
              <h2 id="auth-saved-title">Быстрый вход</h2>
              {savedAccounts.length > 0 && (
                <ul className="auth-saved-list">
                  {savedAccounts.map((account) => (
                    <li key={account.id} className="auth-saved-account">
                      <button
                        className="auth-saved-login"
                        type="button"
                        disabled={Boolean(pending)}
                        onClick={() => actOnSavedAccount(account.id)}
                      >
                        <span>
                          <strong>{account.name}</strong>
                          <small>{account.email}</small>
                        </span>
                        <ArrowRight size={17} aria-hidden="true" />
                      </button>
                      <button
                        className="auth-saved-remove"
                        type="button"
                        disabled={Boolean(pending)}
                        onClick={() => actOnSavedAccount(account.id, true)}
                        aria-label={"Убрать быстрый вход для " + account.email}
                        title="Убрать быстрый вход"
                      >
                        <X size={17} aria-hidden="true" />
                      </button>
                    </li>
                  ))}
                </ul>
              )}
              {quickMessage && (
                <p className="auth-submit-message" role="alert">
                  {quickMessage}
                </p>
              )}
            </section>
          )}

          <form
            ref={formRef}
            className="auth-form"
            onSubmit={submit}
            noValidate
          >
            {isRegister && (
              <div className="auth-field">
                <label htmlFor="auth-name">Ваше имя</label>
                <input
                  id="auth-name"
                  name="name"
                  type="text"
                  autoComplete="name"
                  placeholder="Как к вам обращаться"
                  maxLength={120}
                  required
                  value={values.name}
                  onChange={change}
                  onBlur={blur}
                  aria-invalid={Boolean(errors.name)}
                  aria-describedby={errors.name ? "name-error" : undefined}
                />
                {errors.name && (
                  <p className="auth-field-error" id="name-error">
                    {errors.name}
                  </p>
                )}
              </div>
            )}
            <div className="auth-field">
              <label htmlFor="auth-email">Электронная почта</label>
              <input
                id="auth-email"
                name="email"
                type="email"
                autoComplete="email"
                autoCapitalize="none"
                spellCheck={false}
                placeholder="name@mail.ru"
                maxLength={254}
                required
                value={values.email}
                onChange={change}
                onBlur={blur}
                aria-invalid={Boolean(errors.email)}
                aria-describedby={errors.email ? "email-error" : undefined}
              />
              {errors.email && (
                <p className="auth-field-error" id="email-error">
                  {errors.email}
                </p>
              )}
            </div>
            <div className="auth-field">
              <label htmlFor="auth-password">Пароль</label>
              <div className="auth-password-wrap">
                <input
                  id="auth-password"
                  name="password"
                  type={visible ? "text" : "password"}
                  autoComplete={
                    isRegister ? "new-password" : "current-password"
                  }
                  placeholder={
                    isRegister ? "Придумайте пароль" : "Введите пароль"
                  }
                  minLength={isRegister ? 8 : undefined}
                  maxLength={128}
                  required
                  value={values.password}
                  onChange={change}
                  onBlur={blur}
                  onKeyDown={(event) =>
                    setCapsLock(event.getModifierState("CapsLock"))
                  }
                  onKeyUp={(event) =>
                    setCapsLock(event.getModifierState("CapsLock"))
                  }
                  aria-invalid={Boolean(errors.password)}
                  aria-describedby={
                    [
                      isRegister && "password-hint",
                      errors.password && "password-error",
                      capsLock && "password-caps",
                    ]
                      .filter(Boolean)
                      .join(" ") || undefined
                  }
                />
                <button
                  className="auth-password-toggle"
                  type="button"
                  onClick={() => setVisible((previous) => !previous)}
                  aria-label={visible ? "Скрыть пароль" : "Показать пароль"}
                  aria-controls="auth-password"
                  aria-pressed={visible}
                >
                  {visible ? <EyeOff size={18} /> : <Eye size={18} />}
                </button>
              </div>
              {isRegister && (
                <p className="auth-field-hint" id="password-hint">
                  Не менее 8 символов.
                </p>
              )}
              {errors.password && (
                <p className="auth-field-error" id="password-error">
                  {errors.password}
                </p>
              )}
              {capsLock && (
                <p className="auth-field-hint" id="password-caps" role="status">
                  Включён Caps Lock.
                </p>
              )}
            </div>
            {!isRegister && (
              <label className="auth-remember">
                <input
                  name="remember"
                  type="checkbox"
                  checked={remember}
                  onChange={(event) => setRemember(event.target.checked)}
                />
                <span>Запомнить аккаунт до перезапуска сервера</span>
              </label>
            )}
            <button
              className="auth-submit"
              type="submit"
              disabled={Boolean(pending)}
            >
              {pending === "password"
                ? "Подождите…"
                : isRegister
                  ? "Создать аккаунт"
                  : "Войти"}
              <ArrowRight size={17} />
            </button>
            {message && (
              <p className="auth-submit-message" role="alert">
                {message}
              </p>
            )}
          </form>
        </div>
        <footer className="auth-main-footer">
          <span>Попутно</span>
          <span>Вместе интереснее.</span>
        </footer>
      </section>
    </main>
  );
};
