// Начальные данные для сервиса совместного планирования путешествий «Попутно»

export const initialCurrentUser = {
  id: 'usr_1',
  name: 'Даша Шункевич',
  initials: 'ДШ',
  email: 'dasha.shunkevich@example.com',
  phone: '+375 (29) 123-45-67',
  role: 'user', // 'user' или 'admin'
  avatarColor: '#D4E767',
  city: 'Минск',
  bio: 'Люблю горы, старинные города и неспешный кофе с видом на закат ☕'
};

export const initialUsers = [
  {
    id: 'usr_1',
    name: 'Даша Шункевич',
    initials: 'ДШ',
    email: 'dasha.shunkevich@example.com',
    role: 'user',
    status: 'active',
    joinedAt: '14.09.2026',
    tripsCount: 4
  },
  {
    id: 'usr_2',
    name: 'Илья Ильин',
    initials: 'ИИ',
    email: 'ilya.ilyin@example.com',
    role: 'user',
    status: 'active',
    joinedAt: '18.09.2026',
    tripsCount: 2
  },
  {
    id: 'usr_3',
    name: 'Ксения Семенова',
    initials: 'КС',
    email: 'ksenia.semenova@example.com',
    role: 'user',
    status: 'active',
    joinedAt: '22.09.2026',
    tripsCount: 3
  },
  {
    id: 'usr_4',
    name: 'Михаил Ермаков',
    initials: 'МЕ',
    email: 'mikhail.ermakov@example.com',
    role: 'user',
    status: 'active',
    joinedAt: '25.09.2026',
    tripsCount: 1
  },
  {
    id: 'usr_5',
    name: 'Роман Волков',
    initials: 'РВ',
    email: 'roman.volkov@example.com',
    role: 'user',
    status: 'blocked',
    blockReason: 'Нарушение правил сообщества (спам в комментариях голосований)',
    joinedAt: '01.10.2026',
    tripsCount: 0
  },
  {
    id: 'usr_admin',
    name: 'Администратор системы',
    initials: 'АД',
    email: 'admin@poputno.by',
    role: 'admin',
    status: 'active',
    joinedAt: '01.09.2026',
    tripsCount: 12
  }
];

export const initialDestinations = [
  {
    id: 'dest_1',
    title: 'Гродно и Августовский канал',
    region: 'Гродненская область',
    description: 'Королевский город с мощеными улочками, Старым и Новым замками, костелами и водными шлюзами.',
    badge: 'Популярно для уикенда',
    imageUrl: 'https://images.unsplash.com/photo-1516483638261-f4dbaf036963?auto=format&fit=crop&w=800&q=80',
    tags: ['Архитектура', 'Замки', 'Уютные кофейни', 'Водные прогулки'],
    activeTrips: 18
  },
  {
    id: 'dest_2',
    title: 'Браславские озёра',
    region: 'Витебская область',
    description: 'Озерный край ледникового происхождения. Чистейшая вода, сосновые боры, экотропы и потрясающие закаты на горе Маяк.',
    badge: 'Природа и релакс',
    imageUrl: 'https://images.unsplash.com/photo-1506744038136-46273834b3fb?auto=format&fit=crop&w=800&q=80',
    tags: ['Озёра', 'Палатки / Домики', 'Сап-борды', 'Звёздное небо'],
    activeTrips: 24
  },
  {
    id: 'dest_3',
    title: 'Брест и Беловежская пуща',
    region: 'Брестская область',
    description: 'Легендарная Брестская крепость, фонарщик на Советской улице и первобытный реликтовый лес с зубрами.',
    badge: 'История и фауна',
    imageUrl: 'https://images.unsplash.com/photo-1448375240586-882707db888b?auto=format&fit=crop&w=800&q=80',
    tags: ['История', 'Веломаршруты', 'Зубры', 'Пешеходная улица'],
    activeTrips: 14
  },
  {
    id: 'dest_4',
    title: 'Несвиж и Мирский замок',
    region: 'Минская / Гродненская',
    description: 'Наследие Радзивиллов под охраной ЮНЕСКО: дворцово-парковый ансамбль, бастионы и старинные легенды.',
    badge: 'Топ ЮНЕСКО',
    imageUrl: 'https://images.unsplash.com/photo-1541872703-74c5e44368f9?auto=format&fit=crop&w=800&q=80',
    tags: ['Дворцы', 'Парки', 'Фотолокации', 'Легенды'],
    activeTrips: 9
  }
];

export const initialTrips = [
  {
    id: 'trip_1',
    title: 'Летний отпуск',
    subtitle: 'Гродно и Августовский канал',
    status: 'in_progress', // 'in_progress', 'voting', 'ready', 'completed'
    statusLabel: 'В подготовке',
    destination: 'Гродно, Беларусь',
    dates: '19–21 июня 2027',
    coverImage: 'https://images.unsplash.com/photo-1469854523086-cc02fe5d8800?auto=format&fit=crop&w=1600&q=80',
    coverStyle: 'photo', // 'photo' | 'minimal' | 'gradient'
    creatorId: 'usr_1',
    members: [
      { id: 'usr_1', name: 'Даша Шункевич', initials: 'ДА', role: 'Организатор', color: '#D4E767', status: 'confirmed' },
      { id: 'usr_2', name: 'Илья Ильин', initials: 'ИИ', role: 'Участник', color: '#BDE3FF', status: 'confirmed' },
      { id: 'usr_3', name: 'Ксения Семенова', initials: 'КС', role: 'Участница', color: '#FFD3B6', status: 'confirmed' },
      { id: 'usr_4', name: 'Михаил Ермаков', initials: 'МЕ', role: 'Участник', color: '#D5C4FA', status: 'invited' }
    ],
    note: 'Не спешить. Найти хороший кофе, пройтись пешком и оставить время просто побродить по старинным дворикам.',
    packingList: [
      { id: 'p1', text: 'Билеты на поезд (электронные в приложении)', done: true, by: 'Даша' },
      { id: 'p2', text: 'Плёночный фотоаппарат + 2 катушки', done: true, by: 'Ксения' },
      { id: 'p3', text: 'Удобная обувь для брусчатки', done: false, by: 'Все' },
      { id: 'p4', text: 'Пауэрбанк на 20000 mAh', done: false, by: 'Илья' },
      { id: 'p5', text: 'Ветровки на вечерний катер', done: false, by: 'Все' }
    ],
    routeDays: [
      {
        dayIndex: 0,
        dayName: 'Пятница',
        dateText: '19 июня',
        title: 'Дорога и первые впечатления',
        items: [
          {
            id: 'r_0_1',
            time: '09:30',
            title: 'Поезд Минск — Гродно',
            description: 'Встречаемся на ж/д вокзале за 25 минут до отправления поезда у табло.',
            tag: 'Транспорт',
            tagType: 'travel',
            completed: true
          },
          {
            id: 'r_0_2',
            time: '14:00',
            title: 'Заселиться в апартаменты и выдохнуть',
            description: 'Улица Большая Троицкая. Оставим вещи, переоденемся и пойдем на обед.',
            tag: 'Жилье',
            tagType: 'hotel',
            completed: false
          },
          {
            id: 'r_0_3',
            time: '16:30',
            title: 'Прогулка по старому городу',
            description: 'Советская пешеходная улица, дворики мастеров и кофе в уютной кофейне.',
            tag: 'Пешком · 2 часа',
            tagType: 'walk',
            completed: false
          },
          {
            id: 'r_0_4',
            time: '19:30',
            title: 'Ужин на террасе у замков',
            description: 'Ресторан с панорамным видом на реку Неман и закат.',
            tag: 'Еда и отдых',
            tagType: 'food',
            completed: false
          }
        ]
      },
      {
        dayIndex: 1,
        dayName: 'Суббота',
        dateText: '20 июня',
        title: 'Город в нашем темпе & Замки',
        items: [
          {
            id: 'r_1_1',
            time: '10:00',
            title: 'Завтрак со свежей выпечкой',
            description: 'Выберем место по результатам нашего общего голосования.',
            tag: 'Завтрак',
            tagType: 'food',
            completed: false
          },
          {
            id: 'r_1_2',
            time: '12:00',
            title: 'Старый замок и смотровая площадка',
            description: 'Экскурсия по восстановленным залам и потрясающий вид на реку.',
            tag: 'Культура',
            tagType: 'culture',
            completed: false
          },
          {
            id: 'r_1_3',
            time: '15:30',
            title: 'Выезд на Августовский канал',
            description: 'Шлюз Домбровка, аренда прогулочных байдарок на 2 часа.',
            tag: 'Активный отдых',
            tagType: 'activity',
            completed: false
          }
        ]
      },
      {
        dayIndex: 2,
        dayName: 'Воскресенье',
        dateText: '21 июня',
        title: 'Сувениры, кофе и возвращение',
        items: [
          {
            id: 'r_2_1',
            time: '11:00',
            title: 'Коложская церковь XII века',
            description: 'Один из древнейших храмов Восточной Европы в живописном парке.',
            tag: 'Достопримечательность',
            tagType: 'culture',
            completed: false
          },
          {
            id: 'r_2_2',
            time: '14:30',
            title: 'Обед и покупка сувениров',
            description: 'Керамика, открытки, прощальный кофе в дворике.',
            tag: 'Свободное время',
            tagType: 'walk',
            completed: false
          },
          {
            id: 'r_2_3',
            time: '18:15',
            title: 'Скоростной поезд в Минск',
            description: 'Возвращение домой, обмен фотокарточками в общем чате.',
            tag: 'Транспорт',
            tagType: 'travel',
            completed: false
          }
        ]
      }
    ],
    votes: [
      {
        id: 'v_1',
        category: 'direction',
        categoryLabel: 'Направление',
        title: 'Как проведём отпуск?',
        description: 'Определяем общее настроение и характер поездки',
        author: 'Даша Шункевич',
        createdAt: 'Сегодня в 10:15',
        status: 'active',
        totalVoters: 4,
        myVote: 0,
        options: [
          { id: 'opt_1', text: 'Горы, прогулки и уютные улочки', votes: 3, percent: 75, voters: ['Даша', 'Илья', 'Михаил'] },
          { id: 'opt_2', text: 'Пляжный релакс, озеро и шезлонги', votes: 1, percent: 25, voters: ['Ксения'] }
        ]
      },
      {
        id: 'v_2',
        category: 'hotel',
        categoryLabel: 'Проживание',
        title: 'Где остановимся в Гродно?',
        description: 'Выбираем тип жилья на 2 ночи',
        author: 'Илья Ильин',
        createdAt: 'Вчера в 18:40',
        status: 'active',
        totalVoters: 4,
        myVote: null,
        options: [
          { id: 'opt_2_1', text: 'Просторные апартаменты в центре (исторический дом)', votes: 2, percent: 50, voters: ['Даша', 'Ксения'] },
          { id: 'opt_2_2', text: 'Уютный бутик-отель с включёнными завтраками', votes: 2, percent: 50, voters: ['Илья', 'Михаил'] }
        ]
      },
      {
        id: 'v_3',
        category: 'activity',
        categoryLabel: 'Мероприятия',
        title: 'Активность на субботу днем',
        description: 'Что выберем на Августовском канале?',
        author: 'Ксения Семенова',
        createdAt: '2 дня назад',
        status: 'closed',
        totalVoters: 4,
        myVote: 0,
        options: [
          { id: 'opt_3_1', text: 'Сплав на 4-местной байдарке по шлюзам', votes: 3, percent: 75, voters: ['Даша', 'Илья', 'Ксения'], isWinner: true },
          { id: 'opt_3_2', text: 'Велопрогулка вдоль канала по сосновому лесу', votes: 1, percent: 25, voters: ['Михаил'] }
        ]
      },
      {
        id: 'v_4',
        category: 'dates',
        categoryLabel: 'Даты поездки',
        title: 'В какие даты удобнее выехать?',
        description: 'Согласовываем лучший период для отпуска',
        author: 'Даша Шункевич',
        createdAt: '3 дня назад',
        status: 'closed',
        totalVoters: 4,
        myVote: 0,
        options: [
          { id: 'opt_4_1', text: '19–21 июня (пятница–воскресенье)', votes: 4, percent: 100, voters: ['Даша', 'Илья', 'Ксения', 'Михаил'], isWinner: true },
          { id: 'opt_4_2', text: '26–28 июня (следующие выходные)', votes: 0, percent: 0, voters: [] }
        ]
      }
    ],
    expenses: [
      {
        id: 'exp_1',
        title: 'Билеты на скоростной поезд (туда и обратно)',
        amount: 126.00,
        currency: 'BYN',
        category: 'Транспорт',
        paidBy: 'Даша Шункевич',
        paidById: 'usr_1',
        splitWith: ['Даша Шункевич', 'Илья Ильин', 'Ксения Семенова', 'Михаил Ермаков'],
        date: '18.06.2027',
        receiptUrl: 'https://images.unsplash.com/photo-1554224155-8d04cb21cd6c?auto=format&fit=crop&w=800&q=80',
        receiptName: 'чек_жд_билеты_гродно.pdf'
      },
      {
        id: 'exp_2',
        title: 'Апартаменты в историческом центре (2 ночи)',
        amount: 320.00,
        currency: 'BYN',
        category: 'Жилье',
        paidBy: 'Илья Ильин',
        paidById: 'usr_2',
        splitWith: ['Даша Шункевич', 'Илья Ильин', 'Ксения Семенова', 'Михаил Ермаков'],
        date: '19.06.2027',
        receiptUrl: 'https://images.unsplash.com/photo-1586023492125-27b2c045efd7?auto=format&fit=crop&w=800&q=80',
        receiptName: 'бронь_апартаменты.jpg'
      },
      {
        id: 'exp_3',
        title: 'Ужин в ресторане «Кронон»',
        amount: 184.50,
        currency: 'BYN',
        category: 'Еда',
        paidBy: 'Ксения Семенова',
        paidById: 'usr_3',
        splitWith: ['Даша Шункевич', 'Илья Ильин', 'Ксения Семенова', 'Михаил Ермаков'],
        date: '19.06.2027',
        receiptUrl: null,
        receiptName: null
      },
      {
        id: 'exp_4',
        title: 'Аренда байдарок и снаряжения на канале',
        amount: 90.00,
        currency: 'BYN',
        category: 'Развлечения',
        paidBy: 'Михаил Ермаков',
        paidById: 'usr_4',
        splitWith: ['Даша Шункевич', 'Илья Ильин', 'Ксения Семенова', 'Михаил Ермаков'],
        date: '20.06.2027',
        receiptUrl: 'https://images.unsplash.com/photo-1554224154-26032ffc0d07?auto=format&fit=crop&w=800&q=80',
        receiptName: 'кассовый_чек_прокат_байдарка.jpg'
      }
    ],
    dateOptions: [
      {
        id: 'd_opt_1',
        range: '19–21 июня (Пт–Вс)',
        label: 'Летнее солнцестояние',
        votes: ['usr_1', 'usr_2', 'usr_3', 'usr_4'],
        status: 'best'
      },
      {
        id: 'd_opt_2',
        range: '26–28 июня (Пт–Вс)',
        label: 'Конец июня',
        votes: ['usr_1', 'usr_2'],
        status: 'available'
      },
      {
        id: 'd_opt_3',
        range: '3–5 июля (Пт–Вс)',
        label: 'Июльские праздники',
        votes: ['usr_3'],
        status: 'unavailable'
      }
    ],
    activityLog: [
      { id: 'act_1', user: 'Даша Шункевич', initials: 'ДА', action: 'создала поездку «Летний отпуск»', time: 'Сегодня в 10:14' },
      { id: 'act_2', user: 'Илья Ильин', initials: 'ИИ', action: 'присоединился по ссылке-приглашению', time: 'Сегодня в 10:35' },
      { id: 'act_3', user: 'Ксения Семенова', initials: 'КС', action: 'проголосовала в опросе «Как проведём отпуск?»', time: 'Сегодня в 11:20' },
      { id: 'act_4', user: 'Михаил Ермаков', initials: 'МЕ', action: 'добавил расход «Аренда байдарок» (90 BYN)', time: '2 часа назад' }
    ]
  },
  {
    id: 'trip_2',
    title: 'Осенние Браславы',
    subtitle: 'Озёра, сосны и звёзды',
    status: 'voting',
    statusLabel: 'Голосование',
    destination: 'Браславские озёра',
    dates: '11–13 сентября 2027',
    coverImage: 'https://images.unsplash.com/photo-1506744038136-46273834b3fb?auto=format&fit=crop&w=1600&q=80',
    coverStyle: 'photo',
    creatorId: 'usr_1',
    members: [
      { id: 'usr_1', name: 'Даша Шункевич', initials: 'ДА', role: 'Организатор', color: '#D4E767', status: 'confirmed' },
      { id: 'usr_2', name: 'Илья Ильин', initials: 'ИИ', role: 'Участник', color: '#BDE3FF', status: 'confirmed' }
    ],
    note: 'Взять тёплые свитера, термос и гитару.',
    packingList: [],
    routeDays: [],
    votes: [],
    expenses: [],
    dateOptions: [],
    activityLog: []
  },
  {
    id: 'trip_3',
    title: 'Зимний Брест и пуща',
    subtitle: 'Крепость, пуща и зимний лес',
    status: 'completed',
    statusLabel: 'Завершено',
    destination: 'Брест, Беларусь',
    dates: '5–7 января 2026',
    coverImage: 'https://images.unsplash.com/photo-1448375240586-882707db888b?auto=format&fit=crop&w=1600&q=80',
    coverStyle: 'photo',
    creatorId: 'usr_1',
    members: [
      { id: 'usr_1', name: 'Даша Шункевич', initials: 'ДА', role: 'Организатор', color: '#D4E767', status: 'confirmed' },
      { id: 'usr_2', name: 'Илья Ильин', initials: 'ИИ', role: 'Участник', color: '#BDE3FF', status: 'confirmed' },
      { id: 'usr_3', name: 'Ксения Семенова', initials: 'КС', role: 'Участница', color: '#FFD3B6', status: 'confirmed' }
    ],
    note: 'Было морозно и душевно. Поездка удалась на все 100!',
    packingList: [],
    routeDays: [
      {
        dayIndex: 0,
        dayName: 'День 1',
        dateText: '5 января',
        title: 'Брестская крепость и музей обороны',
        items: []
      }
    ],
    votes: [],
    expenses: [
      {
        id: 'exp_old_1',
        title: 'Гостиница «Веста» (2 номера)',
        amount: 240.00,
        currency: 'BYN',
        category: 'Жилье',
        paidBy: 'Даша Шункевич',
        date: '05.01.2026'
      }
    ],
    dateOptions: [],
    activityLog: []
  }
];
