
const express = require('express');
const sqlite3 = require('sqlite3').verbose();
const nodemailer = require('nodemailer');
const cors = require('cors');
const bodyParser = require('body-parser');
const bcrypt = require('bcrypt');
const jwt = require('jsonwebtoken');
const dotenv = require('dotenv');
const path = require('path');
const fs = require('fs');

dotenv.config();

const app = express();
app.use(cors({
    origin: '*',
    methods: ['GET', 'POST', 'PUT', 'DELETE'],
    allowedHeaders: ['Content-Type', 'Authorization']
}));
app.use(bodyParser.json());
app.use(bodyParser.urlencoded({ extended: true }));

const dbPath = path.join(__dirname, 'fitness.db');
const db = new sqlite3.Database(dbPath, (err) => {
    if (err) {
        console.error('✗ Database connection error:', err.message);
    } else {
        console.log('✓ SQLite database connected');
        initializeDatabase();
    }
});

db.run('PRAGMA foreign_keys = ON');

function initializeDatabase() {
    db.serialize(() => {
        db.run(`
            CREATE TABLE IF NOT EXISTS users (
                id INTEGER PRIMARY KEY AUTOINCREMENT,
                firstName TEXT NOT NULL,
                lastName TEXT NOT NULL,
                email TEXT UNIQUE NOT NULL,
                password TEXT NOT NULL,
                phone TEXT,
                resetCode TEXT,
                city TEXT DEFAULT 'astana',
                role TEXT DEFAULT 'user',
                createdAt DATETIME DEFAULT CURRENT_TIMESTAMP,
                updatedAt DATETIME DEFAULT CURRENT_TIMESTAMP
            )
        `, (err) => {
            if (err) console.error('Users table error:', err);
        });

        db.run('ALTER TABLE users ADD COLUMN resetCode TEXT', (err) => {
            // Игнорируем ошибку, если колонка уже существует
        });

        db.run(`
            CREATE TABLE IF NOT EXISTS bookings (
                id INTEGER PRIMARY KEY AUTOINCREMENT,
                userId INTEGER,
                firstName TEXT NOT NULL,
                lastName TEXT NOT NULL,
                email TEXT NOT NULL,
                phone TEXT NOT NULL,
                city TEXT NOT NULL,
                gym TEXT NOT NULL,
                workoutType TEXT NOT NULL,
                date DATE NOT NULL,
                time TEXT NOT NULL,
                status TEXT DEFAULT 'pending',
                createdAt DATETIME DEFAULT CURRENT_TIMESTAMP,
                updatedAt DATETIME DEFAULT CURRENT_TIMESTAMP,
                FOREIGN KEY (userId) REFERENCES users(id)
            )
        `, (err) => {
            if (err) console.error('Bookings table error:', err);
        });

        db.run(`
            CREATE TABLE IF NOT EXISTS gyms (
                id INTEGER PRIMARY KEY AUTOINCREMENT,
                name TEXT NOT NULL,
                city TEXT NOT NULL,
                address TEXT,
                phone TEXT,
                email TEXT,
                description TEXT,
                rating REAL DEFAULT 0,
                capacity INTEGER DEFAULT 50,
                createdAt DATETIME DEFAULT CURRENT_TIMESTAMP
            )
        `, (err) => {
            if (err) console.error('Gyms table error:', err);
        });

        db.run(`
            CREATE TABLE IF NOT EXISTS workouts (
                id INTEGER PRIMARY KEY AUTOINCREMENT,
                name TEXT NOT NULL,
                city TEXT NOT NULL,
                description TEXT NOT NULL,
                duration TEXT NOT NULL,
                level TEXT NOT NULL,
                price INTEGER DEFAULT 0,
                emoji TEXT,
                trainer TEXT,
                maxParticipants INTEGER DEFAULT 20,
                currentParticipants INTEGER DEFAULT 0,
                createdAt DATETIME DEFAULT CURRENT_TIMESTAMP
            )
        `, (err) => {
            if (err) console.error('Workouts table error:', err);
        });

        db.get('SELECT COUNT(*) as count FROM gyms', (err, row) => {
            if (err) {
                console.error('Gyms count error:', err);
            } else if (row.count === 0) {
                insertInitialData();
            }
        });
    });
}

function insertInitialData() {
    const gyms = [
        ['Invictus Fitness Astana', 'astana', 'ул. Достык, 16', '+7 (7172) 777-771', 'astana@invictus.kz', 'Премиальный фитнес-клуб с современным оборудованием', 4.9, 100],
        ['Fitness Palace', 'astana', 'пр. Туран, 30', '+7 (7172) 777-772', 'info@fitnesspalace.kz', 'Крупнейший фитнес-центр в столице', 4.8, 150],
        ['Winox', 'astana', 'пр. Тәуелсіздік, 32', '+7 (7172) 777-773', 'contact@winox.kz', 'Спортивный комплекс с бассейном', 4.7, 120],
        ['Fidelity Fit&Well', 'almaty', 'ДЦ "Нурлы Тау"', '+7 (727) 777-771', 'almaty@fidelity.kz', 'Сеть премиум-класса', 4.9, 100],
        ['Invictus Fitness Almaty', 'almaty', 'пр. Аль-Фараби, 77/8', '+7 (727) 777-772', 'almaty@invictus.kz', 'Лучший тренажерный зал Алматы', 4.9, 120],
        ['World Class', 'almaty', 'ул. Наурызбай Батыра, 89', '+7 (727) 777-773', 'info@worldclass.kz', 'Мировой стандарт фитнеса', 4.8, 150],
        ['Kasiyet', 'shymkent', 'ул. Желтоксан, 17', '+7 (7252) 777-771', 'info@kasiyet.kz', 'Популярный фитнес-центр Шымкента', 4.7, 80],
        ['Royal Fitness', 'shymkent', 'пр. Кунаева, 15', '+7 (7252) 777-772', 'royal@shymkent.kz', 'Отличный зал для всех уровней', 4.6, 60],
        ['Kaspiy Fitness', 'shymkent', 'пр. Тауке хана, 43', '+7 (7252) 777-773', 'kaspiy@shymkent.kz', 'Современный тренажерный зал', 4.8, 70]
    ];

    gyms.forEach(gym => {
        db.run(
            'INSERT INTO gyms (name, city, address, phone, email, description, rating, capacity) VALUES (?, ?, ?, ?, ?, ?, ?, ?)',
            gym
        );
    });

    const workouts = [
        // Astana
        ['Жаттығу залы', 'astana', 'Жаттығу залына еркін бару', 'Шектеусіз', 'Барлық деңгейлер', 3000, '🏋️‍♂️', 'Кезекші бапкер', 50],
        ['Йога', 'astana', 'Икемділікті дамыту және релаксация', '60 мин', 'Барлық деңгейлер', 4000, '🧘', 'Алия', 20],
        ['Бассейн', 'astana', 'Еркін жүзу', '90 мин', 'Барлық деңгейлер', 5000, '🏊', 'Бапкер', 30],
        ['Кроссфит', 'astana', 'Қарқынды кешенді жаттығулар', '60 мин', 'Алдыңғы қатарлы', 5500, '⚡', 'Евгений', 15],
        ['Бокс', 'astana', 'Соққы қою және төзімділік', '90 мин', 'Барлық деңгейлер', 5000, '🥊', 'Серік', 12],
        ['Пилатес', 'astana', 'Кор бұлшықеттерін қатайту', '60 мин', 'Барлық деңгейлер', 4000, '🤸', 'Мария', 15],
        ['Сайклинг', 'astana', 'Қарқынды веложаттығулар', '45 мин', 'Орташа', 3500, '🚴', 'Дмитрий', 20],
        ['Стретчинг', 'astana', 'Созылу және босаңсу', '60 мин', 'Барлық деңгейлер', 3000, '🧘‍♀️', 'Анель', 20],

        // Almaty
        ['Жаттығу залы', 'almaty', 'Жаттығу залына еркін бару', 'Шектеусіз', 'Барлық деңгейлер', 3500, '🏋️‍♂️', 'Кезекші бапкер', 50],
        ['Йога', 'almaty', 'Хатха йога', '60 мин', 'Барлық деңгейлер', 4000, '🧘', 'Динара', 20],
        ['Сайклинг', 'almaty', 'Қарқынды веложаттығулар', '45 мин', 'Орташа', 4000, '🚴', 'Арман', 25],
        ['Бассейн', 'almaty', 'Еркін жүзу', '90 мин', 'Барлық деңгейлер', 6000, '🏊', 'Бапкер', 30],
        ['Кроссфит', 'almaty', 'Қарқынды жаттығулар', '60 мин', 'Алдыңғы қатарлы', 6000, '⚡', 'Әлішер', 15],
        ['Бокс', 'almaty', 'Бокстан жеке жаттығулар', '90 мин', 'Барлық деңгейлер', 5500, '🥊', 'Марат', 10],
        ['Зумба', 'almaty', 'Би аэробикасы', '60 мин', 'Барлық деңгейлер', 4500, '💃', 'Әсем', 30],
        ['Стретчинг', 'almaty', 'Созылу', '60 мин', 'Барлық деңгейлер', 3500, '🧘‍♀️', 'Зарина', 20],

        // Shymkent
        ['Жаттығу залы', 'shymkent', 'Жаттығу залына еркін бару', 'Шектеусіз', 'Барлық деңгейлер', 2500, '🏋️‍♂️', 'Кезекші бапкер', 50],
        ['Бокс', 'shymkent', 'Соққы қою', '90 мин', 'Барлық деңгейлер', 4000, '🥊', 'Қайрат', 15],
        ['ММА', 'shymkent', 'Аралас жекпе-жек', '90 мин', 'Орташа+', 5000, '🥋', 'Бақыт', 12],
        ['Йога', 'shymkent', 'Классикалық йога', '60 мин', 'Барлық деңгейлер', 3000, '🧘', 'Сәуле', 20],
        ['Кроссфит', 'shymkent', 'Кроссфит жаттығулары', '60 мин', 'Алдыңғы қатарлы', 4500, '⚡', 'Тимур', 15],
        ['Би', 'shymkent', 'Заманауи би сабақтары', '60 мин', 'Барлық деңгейлер', 3500, '💃', 'Айнұр', 25]
    ];

    workouts.forEach(workout => {
        db.run(
            'INSERT INTO workouts (name, city, description, duration, level, price, emoji, trainer, maxParticipants) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?)',
            workout
        );
    });

    console.log('✓ Database initialized with sample data');
}

const transporter = nodemailer.createTransport({
    service: 'gmail',
    auth: {
        user: process.env.EMAIL_USER || 'profitness258@gmail.com',
        pass: process.env.EMAIL_PASSWORD || 'aljy qljj wjwk ekid' // Needs real app password
    }
});

async function sendEmail(to, subject, html) {
    try {
        await transporter.sendMail({
            from: '"FitnessPro Premium" <profitness258@gmail.com>', // MUST BE A VALID FORMAT
            to,
            subject,
            html
        });
        console.log(`✓ Email sent to ${to}`);
        return true;
    } catch (error) {
        console.error('✗ Email error:', error.message);
        return false;
    }
}

function promiseQuery(query, params = []) {
    return new Promise((resolve, reject) => {
        db.run(query, params, function (err) {
            if (err) reject(err);
            else resolve(this);
        });
    });
}

function promiseGet(query, params = []) {
    return new Promise((resolve, reject) => {
        db.get(query, params, (err, row) => {
            if (err) reject(err);
            else resolve(row);
        });
    });
}

function promiseAll(query, params = []) {
    return new Promise((resolve, reject) => {
        db.all(query, params, (err, rows) => {
            if (err) reject(err);
            else resolve(rows || []);
        });
    });
}

app.get('/api/cities', (req, res) => {
    res.json({
        cities: ['astana', 'almaty', 'shymkent']
    });
});

app.get('/api/workouts/:city', async (req, res) => {
    try {
        const workouts = await promiseAll(
            'SELECT * FROM workouts WHERE city = ? ORDER BY name ASC',
            [req.params.city]
        );
        res.json({ success: true, data: workouts });
    } catch (error) {
        res.status(500).json({ success: false, error: error.message });
    }
});

app.get('/api/gyms/:city', async (req, res) => {
    try {
        const gyms = await promiseAll(
            'SELECT id, name, city, address, phone, email, description, rating, capacity FROM gyms WHERE city = ? ORDER BY rating DESC',
            [req.params.city]
        );
        res.json({ success: true, data: gyms });
    } catch (error) {
        res.status(500).json({ success: false, error: error.message });
    }
});

app.post('/api/book', async (req, res) => {
    const { firstName, lastName, phone, email, gym, workoutType, date, time, city, language } = req.body;

    if (!firstName || !lastName || !phone || !email || !gym || !workoutType || !date || !time) {
        return res.status(400).json({ success: false, message: 'All fields are required' });
    }

    try {
        const result = await promiseQuery(
            `INSERT INTO bookings (firstName, lastName, email, phone, city, gym, workoutType, date, time, status) 
             VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, 'pending')`,
            [firstName, lastName, email, phone, city, gym, workoutType, date, time]
        );

        const emailTemplate = language === 'ru' ? `
            <!DOCTYPE html>
            <html>
            <head>
                <meta charset="UTF-8">
                <style>
                    body { font-family: Arial, sans-serif; background: #f5f5f5; margin: 0; padding: 0; }
                    .container { max-width: 600px; margin: 20px auto; background: white; padding: 40px; border-radius: 10px; box-shadow: 0 2px 10px rgba(0,0,0,0.1); }
                    .header { background: linear-gradient(135deg, #ff6b35, #1ab7ea); color: white; padding: 30px; border-radius: 10px; margin-bottom: 30px; text-align: center; }
                    .content { color: #333; line-height: 1.8; }
                    .info { background: #f9f9f9; padding: 20px; border-radius: 8px; margin: 20px 0; border-left: 4px solid #ff6b35; }
                    .info p { margin: 10px 0; }
                    .info strong { color: #ff6b35; }
                    .footer { color: #999; font-size: 12px; margin-top: 30px; text-align: center; border-top: 1px solid #eee; padding-top: 20px; }
                </style>
            </head>
            <body>
                <div class="container">
                    <div class="header">
                        <h1>✓ Сіздің жаттығуыңыз брондалды!</h1>
                    </div>
                    <div class="content">
                        <p>FitnessPro-ны таңдағаныңызға рақмет!</p>
                        <div class="info">
                            <p><strong>Аты-жөні:</strong> ${firstName} ${lastName}</p>
                            <p><strong>Телефон:</strong> ${phone}</p>
                            <p><strong>Email:</strong> ${email}</p>
                            <p><strong>Қала:</strong> ${city.charAt(0).toUpperCase() + city.slice(1)}</p>
                            <p><strong>Зал:</strong> ${gym}</p>
                            <p><strong>Жаттығу:</strong> ${workoutType}</p>
                            <p><strong>Күні:</strong> ${new Date(date).toLocaleDateString('ru-RU')}</p>
                            <p><strong>Уақыты:</strong> ${time}</p>
                        </div>
                        <p>Бұл электрондық поштаға сіздің брондарыңыз туралы хабарламалар келеді.</p>
                        <p>Егер сұрақтарыңыз болса, бізбен байланысыңыз: <strong>+7 (777) 777-7777</strong></p>
                    </div>
                    <div class="footer">
                        <p>FitnessPro © 2026. Біздің клубта күтеміз!</p>
                    </div>
                </div>
            </body>
            </html>
        ` : `
            <!DOCTYPE html>
            <html>
            <head>
                <meta charset="UTF-8">
                <style>
                    body { font-family: Arial, sans-serif; background: #f5f5f5; margin: 0; padding: 0; }
                    .container { max-width: 600px; margin: 20px auto; background: white; padding: 40px; border-radius: 10px; box-shadow: 0 2px 10px rgba(0,0,0,0.1); }
                    .header { background: linear-gradient(135deg, #ff6b35, #1ab7ea); color: white; padding: 30px; border-radius: 10px; margin-bottom: 30px; text-align: center; }
                    .content { color: #333; line-height: 1.8; }
                    .info { background: #f9f9f9; padding: 20px; border-radius: 8px; margin: 20px 0; border-left: 4px solid #ff6b35; }
                    .info p { margin: 10px 0; }
                    .info strong { color: #ff6b35; }
                    .footer { color: #999; font-size: 12px; margin-top: 30px; text-align: center; border-top: 1px solid #eee; padding-top: 20px; }
                </style>
            </head>
            <body>
                <div class="container">
                    <div class="header">
                        <h1>✓ Your booking confirmed!</h1>
                    </div>
                    <div class="content">
                        <p>Thank you for choosing FitnessPro!</p>
                        <div class="info">
                            <p><strong>Name:</strong> ${firstName} ${lastName}</p>
                            <p><strong>Phone:</strong> ${phone}</p>
                            <p><strong>Email:</strong> ${email}</p>
                            <p><strong>City:</strong> ${city.charAt(0).toUpperCase() + city.slice(1)}</p>
                            <p><strong>Gym:</strong> ${gym}</p>
                            <p><strong>Workout:</strong> ${workoutType}</p>
                            <p><strong>Date:</strong> ${new Date(date).toLocaleDateString('en-US')}</p>
                            <p><strong>Time:</strong> ${time}</p>
                        </div>
                        <p>You will receive notifications about your bookings at this email address.</p>
                        <p>If you have any questions, contact us: <strong>+7 (777) 777-7777</strong></p>
                    </div>
                    <div class="footer">
                        <p>FitnessPro © 2026. See you at our club!</p>
                    </div>
                </div>
            </body>
            </html>
        `;

        await sendEmail(email,
            language === 'ru' ? '✓ Сіздің жаттығуыңыз брондалды - FitnessPro' : '✓ Your booking confirmed - FitnessPro',
            emailTemplate
        );

        await sendEmail(
            'profitness258@gmail.com',
            `Жаңа бронь - ${firstName} ${lastName}`,
            `<h2>${firstName} ${lastName} жіберген жаңа бронь</h2>${emailTemplate}`
        );

        res.json({
            success: true,
            message: language === 'ru' ? 'Брондау қабылданды!' : 'Booking confirmed!',
            bookingId: result.lastID
        });

    } catch (error) {
        console.error('Booking error:', error);
        res.status(500).json({ success: false, error: error.message });
    }
});
app.get('/api/bookings', async (req, res) => {
    try {
        const bookings = await promiseAll(
            'SELECT * FROM bookings ORDER BY createdAt DESC'
        );
        res.json({ success: true, data: bookings });
    } catch (error) {
        res.status(500).json({ success: false, error: error.message });
    }
});

app.get('/api/bookings/:id', async (req, res) => {
    try {
        const booking = await promiseGet(
            'SELECT * FROM bookings WHERE id = ?',
            [req.params.id]
        );
        res.json({ success: true, data: booking });
    } catch (error) {
        res.status(500).json({ success: false, error: error.message });
    }
});
app.put('/api/bookings/:id', async (req, res) => {
    try {
        await promiseQuery(
            'UPDATE bookings SET status = ?, updatedAt = CURRENT_TIMESTAMP WHERE id = ?',
            [req.body.status, req.params.id]
        );
        const booking = await promiseGet('SELECT * FROM bookings WHERE id = ?', [req.params.id]);
        res.json({ success: true, data: booking });
    } catch (error) {
        res.status(500).json({ success: false, error: error.message });
    }
});

app.delete('/api/bookings/:id', async (req, res) => {
    try {
        await promiseQuery('DELETE FROM bookings WHERE id = ?', [req.params.id]);
        res.json({ success: true, message: 'Booking deleted' });
    } catch (error) {
        res.status(500).json({ success: false, error: error.message });
    }
});

app.post('/api/auth/register', async (req, res) => {
    const { firstName, lastName, email, password, phone } = req.body;

    try {
        const existingUser = await promiseGet('SELECT id FROM users WHERE email = ?', [email]);
        if (existingUser) {
            return res.status(400).json({ success: false, message: 'User already exists' });
        }

        const hashedPassword = await bcrypt.hash(password, 10);

        const result = await promiseQuery(
            'INSERT INTO users (firstName, lastName, email, password, phone) VALUES (?, ?, ?, ?, ?)',
            [firstName, lastName, email, hashedPassword, phone]
        );

        const token = jwt.sign({ userId: result.lastID }, process.env.JWT_SECRET || 'your_secret_key', { expiresIn: '24h' });

        res.json({
            success: true,
            message: 'User registered successfully',
            token,
            user: {
                id: result.lastID,
                firstName,
                lastName,
                email
            }
        });

    } catch (error) {
        res.status(500).json({ success: false, error: error.message });
    }
});

app.post('/api/auth/login', async (req, res) => {
    const { email, password } = req.body;

    try {
        const user = await promiseGet('SELECT * FROM users WHERE email = ?', [email]);

        if (!user) {
            return res.status(400).json({ success: false, message: 'User not found' });
        }

        const passwordMatch = await bcrypt.compare(password, user.password);
        if (!passwordMatch) {
            return res.status(400).json({ success: false, message: 'Invalid password' });
        }

        const token = jwt.sign({ userId: user.id }, process.env.JWT_SECRET || 'your_secret_key', { expiresIn: '24h' });

        res.json({
            success: true,
            token,
            user: {
                id: user.id,
                firstName: user.firstName,
                lastName: user.lastName,
                email: user.email
            }
        });

    } catch (error) {
        res.status(500).json({ success: false, error: error.message });
    }
});

app.post('/api/auth/forgot-password', async (req, res) => {
    const { email } = req.body;
    try {
        const user = await promiseGet('SELECT * FROM users WHERE email = ?', [email]);
        if (!user) {
            return res.status(404).json({ success: false, message: 'Пользователь не найден' });
        }

        const resetCode = Math.floor(1000 + Math.random() * 9000).toString(); // 4 digits

        await promiseQuery('UPDATE users SET resetCode = ? WHERE email = ?', [resetCode, email]);

        const mailHtml = `
            <h2>Құпия сөзді қалпына келтіру / Восстановление пароля</h2>
            <p>Ваш код для восстановления пароля: <strong>${resetCode}</strong></p>
        `;

        await sendEmail(email, 'Восстановление пароля - FitnessPro', mailHtml);

        res.json({ success: true, message: 'Код отправлен на почту' });
    } catch (error) {
        res.status(500).json({ success: false, error: error.message });
    }
});

app.post('/api/auth/reset-password', async (req, res) => {
    const { email, code, newPassword } = req.body;
    try {
        const user = await promiseGet('SELECT * FROM users WHERE email = ? AND resetCode = ?', [email, code]);
        if (!user) {
            return res.status(400).json({ success: false, message: 'Неверный код или email' });
        }

        const hashedPassword = await bcrypt.hash(newPassword, 10);
        await promiseQuery('UPDATE users SET password = ?, resetCode = NULL WHERE email = ?', [hashedPassword, email]);

        res.json({ success: true, message: 'Пароль успешно изменен' });
    } catch (error) {
        res.status(500).json({ success: false, error: error.message });
    }
});

app.put('/api/users/:email', async (req, res) => {
    const { email } = req.params;
    const { firstName, lastName, phone } = req.body;

    try {
        await promiseQuery(
            'UPDATE users SET firstName = ?, lastName = ?, phone = ? WHERE email = ?',
            [firstName, lastName, phone, email]
        );
        res.json({ success: true, message: 'Профиль обновлен' });
    } catch (error) {
        res.status(500).json({ success: false, error: error.message });
    }
});

const PORT = process.env.PORT || 3000;
app.listen(PORT, () => {
    console.log(`
╔════════════════════════════════════════╗
║   🏋️  FitnessPro Server Started      ║
║   Server: http://localhost:${PORT}      ║
║   API: http://localhost:${PORT}/api    ║
║   Database: SQLite(fitness.db)       ║
║   Environment: ${process.env.NODE_ENV || 'development'}       ║
╚════════════════════════════════════════╝
        `);
});

module.exports = app;