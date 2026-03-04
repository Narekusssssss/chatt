-- 1. Таблица пользователей
CREATE TABLE users (
    user_id SERIAL PRIMARY KEY,
    username VARCHAR(50) UNIQUE NOT NULL,
    phone_number VARCHAR(15) UNIQUE NOT NULL,
    avatar_url TEXT,
    status TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- 2. Таблица чатов (диалоги и группы)
CREATE TABLE chats (
    chat_id SERIAL PRIMARY KEY,
    type VARCHAR(10) CHECK (type IN ('private', 'group')), -- тип: личный или групповой
    title VARCHAR(100), -- только для групп
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- 3. Связующая таблица (кто в каком чате состоит)
CREATE TABLE chat_members (
    chat_id INTEGER REFERENCES chats(chat_id) ON DELETE CASCADE,
    user_id INTEGER REFERENCES users(user_id) ON DELETE CASCADE,
    joined_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (chat_id, user_id)
);

-- 4. Таблица сообщений
CREATE TABLE messages (
    message_id SERIAL PRIMARY KEY,
    chat_id INTEGER REFERENCES chats(chat_id) ON DELETE CASCADE,
    sender_id INTEGER REFERENCES users(user_id),
    content TEXT NOT NULL,
    type VARCHAR(10) DEFAULT 'text', -- text, image, video, file
    is_read BOOLEAN DEFAULT FALSE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Индексы для ускорения поиска сообщений в чате
CREATE INDEX idx_messages_chat_id ON messages(chat_id);
-- Представление для списка чатов пользователя с последним сообщением
CREATE VIEW user_chat_list AS
SELECT 
    cm.user_id,
    c.chat_id,
    c.title,
    c.type,
    m.content AS last_message,
    m.created_at AS last_message_time
FROM chat_members cm
JOIN chats c ON cm.chat_id = c.chat_id
LEFT JOIN LATERAL (
    SELECT content, created_at 
    FROM messages 
    WHERE chat_id = c.chat_id 
    ORDER BY created_at DESC LIMIT 1
) m ON true;