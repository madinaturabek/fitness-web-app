
const express = require('express');
const mongoose = require('mongoose');
const nodemailer = require('nodemailer');
const cors = require('cors');
const bodyParser = require('body-parser');
const dotenv = require('dotenv');
const bcrypt = require('bcrypt');
const jwt = require('jsonwebtoken');

dotenv.config();

const app = express();
app.use(cors());
app.use(bodyParser.json());
app.use(bodyParser.urlencoded({ extended: true }));

mongoose.connect('mongodb://localhost:27017/fitness-booking', {
    useNewUrlParser: true,
    useUnifiedTopology: true
}).then(() => {
    console.log('✓ MongoDB connected successfully');
}).catch(err => {
    console.error('✗ MongoDB connection error:', err);
});
const userSchema = new mongoose.Schema({
    firstName: String,
    lastName: String,
    email: { type: String, unique: true, required: true },
    phone: String,
    password: String,
    city: { type: String, default: 'astana' },
    role: { type: String, default: 'user' },
    createdAt: { type: Date, default: Date.now },
    updatedAt: { type: Date, default: Date.now }
});

const bookingSchema = new mongoose.Schema({
    userId: mongoose.Schema.Types.ObjectId,
    firstName: String,
    lastName: String,
    email: String,
    phone: String,
    city: String,
    gym: String,
    workoutType: String,
    date: Date,
    time: String,
    status: { type: String, default: 'pending' },
    createdAt: { type: Date, default: Date.now },
    updatedAt: { type: Date, default: Date.now }
});

const gymSchema = new mongoose.Schema({
    name: String,
    city: String,
    address: String,
    phone: String,
    email: String,
    avatar: String,
    workouts: [String],
    schedule: {
        monday: String,
        tuesday: String,
        wednesday: String,
        thursday: String,
        friday: String,
        saturday: String,
        sunday: String
    },
    description: String,
    rating: { type: Number, default: 0 },
    capacity: Number,
    createdAt: { type: Date, default: Date.now }
});

// Workout Schema
const workoutSchema = new mongoose.Schema({
    name: String,
    city: String,
    description: String,
    duration: String,
    level: String,
    price: Number,
    emoji: String,
    trainer: String,
    capacity: Number,
    maxParticipants: { type: Number, default: 20 },
    currentParticipants: { type: Number, default: 0 },
    createdAt: { type: Date, default: Date.now }
});

// Models
const User = mongoose.model('User', userSchema);
const Booking = mongoose.model('Booking', bookingSchema);
const Gym = mongoose.model('Gym', gymSchema);
const Workout = mongoose.model('Workout', workoutSchema);

// ============= EMAIL CONFIGURATION =============
const transporter = nodemailer.createTransport({
    service: 'gmail',
    auth: {
        user: process.env.EMAIL_USER || 'сюда п',
        pass: process.env.EMAIL_PASSWORD || 'парооль'
    }
});

async function sendEmail(to, subject, html) {
    try {
        await transporter.sendMail({
            from: 'сюда почтц',
            to,
            subject,
            html
        });
        console.log(`✓ Email sent to ${to}`);
        return true;
    } catch (error) {
        console.error('✗ Email error:', error);
        return false;
    }
}

app.get('/api/cities', (req, res) => {
    res.json({
        cities: ['astana', 'almaty', 'shymkent']
    });
});

app.get('/api/workouts/:city', async (req, res) => {
    try {
        const workouts = await Workout.find({ city: req.params.city });
        res.json({ success: true, data: workouts });
    } catch (error) {
        res.status(500).json({ success: false, error: error.message });
    }
});

app.get('/api/gyms/:city', async (req, res) => {
    try {
        const gyms = await Gym.find({ city: req.params.city });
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
        const booking = new Booking({
            firstName,
            lastName,
            email,
            phone,
            city,
            gym,
            workoutType,
            date: new Date(date),
            time,
            status: 'pending'
        });

        await booking.save();

        const emailTemplate = language === 'ru' ? `
            <!DOCTYPE html>
            <html>
            <head>
                <style>
                    body { font-family: Arial, sans-serif; background: #f5f5f5; }
                    .container { max-width: 600px; margin: 0 auto; background: white; padding: 30px; border-radius: 10px; }
                    .header { background: linear-gradient(135deg, #ff6b35, #1ab7ea); color: white; padding: 20px; border-radius: 10px; margin-bottom: 20px; }
                    .content { color: #333; line-height: 1.6; }
                    .info { background: #f9f9f9; padding: 15px; border-radius: 8px; margin: 15px 0; }
                    .info p { margin: 8px 0; }
                    .footer { color: #999; font-size: 12px; margin-top: 20px; text-align: center; }
                </style>
            </head>
            <body>
                <div class="container">
                    <div class="header">
                        <h1>✓ Ваша тренировка забронирована!</h1>
                    </div>
                    <div class="content">
                        <p>Спасибо за выбор FitnessPro!</p>
                        <div class="info">
                            <p><strong>Имя:</strong> ${firstName} ${lastName}</p>
                            <p><strong>Телефон:</strong> ${phone}</p>
                            <p><strong>Email:</strong> ${email}</p>
                            <p><strong>Город:</strong> ${city.charAt(0).toUpperCase() + city.slice(1)}</p>
                            <p><strong>Зал:</strong> ${gym}</p>
                            <p><strong>Тренировка:</strong> ${workoutType}</p>
                            <p><strong>Дата:</strong> ${new Date(date).toLocaleDateString('ru-RU')}</p>
                            <p><strong>Время:</strong> ${time}</p>
                        </div>
                        <p>На этот email будут приходить уведомления о ваших бронированиях.</p>
                        <p>Если у вас есть вопросы, свяжитесь с нами: +7 (777) 777-7777</p>
                    </div>
                    <div class="footer">
                        <p>FitnessPro © 2026. Ждём вас в нашем клубе!</p>
                    </div>
                </div>
            </body>
            </html>
        ` : `
            <!DOCTYPE html>
            <html>
            <head>
                <style>
                    body { font-family: Arial, sans-serif; background: #f5f5f5; }
                    .container { max-width: 600px; margin: 0 auto; background: white; padding: 30px; border-radius: 10px; }
                    .header { background: linear-gradient(135deg, #ff6b35, #1ab7ea); color: white; padding: 20px; border-radius: 10px; margin-bottom: 20px; }
                    .content { color: #333; line-height: 1.6; }
                    .info { background: #f9f9f9; padding: 15px; border-radius: 8px; margin: 15px 0; }
                    .info p { margin: 8px 0; }
                    .footer { color: #999; font-size: 12px; margin-top: 20px; text-align: center; }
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
                        <p>If you have any questions, contact us: +7 (777) 777-7777</p>
                    </div>
                    <div class="footer">
                        <p>FitnessPro © 2026. See you at our club!</p>
                    </div>
                </div>
            </body>
            </html>
        `;

        await sendEmail(email, 
            language === 'ru' ? '✓ Ваша тренировка забронирована - FitnessPro' : '✓ Your booking confirmed - FitnessPro',
            emailTemplate
        );

        await sendEmail(
            'сюда почту',
            `Новое бронирование - ${firstName} ${lastName}`,
            `<h2>Новое бронирование</h2>${emailTemplate}`
        );

        res.json({
            success: true,
            message: language === 'ru' ? 'Бронирование принято!' : 'Booking confirmed!',
            bookingId: booking._id
        });

    } catch (error) {
        console.error('Booking error:', error);
        res.status(500).json({ success: false, error: error.message });
    }
});

app.get('/api/bookings', async (req, res) => {
    try {
        const bookings = await Booking.find().sort({ createdAt: -1 });
        res.json({ success: true, data: bookings });
    } catch (error) {
        res.status(500).json({ success: false, error: error.message });
    }
});

app.get('/api/bookings/:id', async (req, res) => {
    try {
        const booking = await Booking.findById(req.params.id);
        res.json({ success: true, data: booking });
    } catch (error) {
        res.status(500).json({ success: false, error: error.message });
    }
});

app.put('/api/bookings/:id', async (req, res) => {
    try {
        const booking = await Booking.findByIdAndUpdate(req.params.id, req.body, { new: true });
        res.json({ success: true, data: booking });
    } catch (error) {
        res.status(500).json({ success: false, error: error.message });
    }
});

app.delete('/api/bookings/:id', async (req, res) => {
    try {
        await Booking.findByIdAndDelete(req.params.id);
        res.json({ success: true, message: 'Booking deleted' });
    } catch (error) {
        res.status(500).json({ success: false, error: error.message });
    }
});

app.post('/api/auth/register', async (req, res) => {
    const { firstName, lastName, email, password, phone } = req.body;

    try {
        const existingUser = await User.findOne({ email });
        if (existingUser) {
            return res.status(400).json({ success: false, message: 'User already exists' });
        }

        const hashedPassword = await bcrypt.hash(password, 10);
        const user = new User({
            firstName,
            lastName,
            email,
            password: hashedPassword,
            phone
        });

        await user.save();

        const token = jwt.sign({ userId: user._id }, process.env.JWT_SECRET || 'your_secret_key', { expiresIn: '24h' });

        res.json({
            success: true,
            message: 'User registered successfully',
            token,
            user: {
                id: user._id,
                firstName: user.firstName,
                lastName: user.lastName,
                email: user.email
            }
        });

    } catch (error) {
        res.status(500).json({ success: false, error: error.message });
    }
});

app.post('/api/auth/login', async (req, res) => {
    const { email, password } = req.body;

    try {
        const user = await User.findOne({ email });
        if (!user) {
            return res.status(400).json({ success: false, message: 'User not found' });
        }

        const passwordMatch = await bcrypt.compare(password, user.password);
        if (!passwordMatch) {
            return res.status(400).json({ success: false, message: 'Invalid password' });
        }

        const token = jwt.sign({ userId: user._id }, process.env.JWT_SECRET || 'your_secret_key', { expiresIn: '24h' });

        res.json({
            success: true,
            token,
            user: {
                id: user._id,
                firstName: user.firstName,
                lastName: user.lastName,
                email: user.email
            }
        });

    } catch (error) {
        res.status(500).json({ success: false, error: error.message });
    }
});

async function initializeDatabase() {
    try {
        const gymCount = await Gym.countDocuments();
        if (gymCount === 0) {
            const gymsData = [
                {
                    name: 'PowerGym Downtown',
                    city: 'astana',
                    address: 'пр. Нуржау, 1',
                    phone: '+7 (717) 777-7717',
                    workouts: ['Йога', 'Силовые тренировки', 'Кардио', 'Пилатес'],
                    capacity: 50
                },
                {
                    name: 'FitnessPro Elite',
                    city: 'astana',
                    address: 'ул. Достык, 100',
                    phone: '+7 (717) 777-7718',
                    workouts: ['Зумба', 'Кроссфит', 'Йога'],
                    capacity: 35
                },
                {
                    name: 'AlmatyFit Plus',
                    city: 'almaty',
                    address: 'ул. Фурманова, 123',
                    phone: '+7 (727) 777-7720',
                    workouts: ['Бокс', 'Кардио', 'Силовые тренировки'],
                    capacity: 45
                },
                {
                    name: 'Mountain Power Gym',
                    city: 'almaty',
                    address: 'ул. Панфилова, 45',
                    phone: '+7 (727) 777-7721',
                    workouts: ['Циклинг', 'Йога', 'Пилатес'],
                    capacity: 40
                },
                {
                    name: 'ShymkentPower',
                    city: 'shymkent',
                    address: 'пр. Республики, 45',
                    phone: '+7 (7252) 777-7722',
                    workouts: ['MMA', 'Танцы', 'Кардио'],
                    capacity: 30
                }
            ];

            await Gym.insertMany(gymsData);
            console.log('✓ Gyms initialized');
        }

        const workoutCount = await Workout.countDocuments();
        if (workoutCount === 0) {
            const workoutsData = [
                { name: 'Йога', city: 'astana', description: 'Развитие гибкости и релаксация', duration: '60 мин', level: 'Все уровни', emoji: '🧘', price: 3000 },
                { name: 'Силовые тренировки', city: 'astana', description: 'Наращивание мышц и выносливость', duration: '90 мин', level: 'Средний+', emoji: '💪', price: 5000 },
                { name: 'Кардио', city: 'astana', description: 'Сжигание жира, здоровье сердца', duration: '45 мин', level: 'Средний', emoji: '🏃', price: 3500 },
                { name: 'Пилатес', city: 'astana', description: 'Укрепление мышц корпуса', duration: '50 мин', level: 'Все уровни', emoji: '🤸', price: 3500 },
                { name: 'Зумба', city: 'astana', description: 'Танцевальная аэробика', duration: '60 мин', level: 'Все уровни', emoji: '🎉', price: 4000 },
                { name: 'Кроссфит', city: 'astana', description: 'Интенсивные комплексные тренировки', duration: '60 мин', level: 'Продвинутый', emoji: '⚡', price: 5500 },
                
                { name: 'Йога', city: 'almaty', description: 'Развитие гибкости и релаксация', duration: '60 мин', level: 'Все уровни', emoji: '🧘', price: 3000 },
                { name: 'Силовые тренировки', city: 'almaty', description: 'Наращивание мышц и выносливость', duration: '90 мин', level: 'Средний+', emoji: '💪', price: 5000 },
                { name: 'Кардио', city: 'almaty', description: 'Сжигание жира, здоровье сердца', duration: '45 мин', level: 'Средний', emoji: '🏃', price: 3500 },
                { name: 'Бассейн', city: 'almaty', description: 'Плавание и водные упражнения', duration: '60 мин', level: 'Все уровни', emoji: '🏊', price: 4000 },
                { name: 'Циклинг', city: 'almaty', description: 'Интенсивные велотренировки', duration: '50 мин', level: 'Средний', emoji: '🚴', price: 3500 },
                { name: 'Бокс', city: 'almaty', description: 'Боксерская тренировка и самооборона', duration: '75 мин', level: 'Продвинутый', emoji: '🥊', price: 5000 },
                
                { name: 'Йога', city: 'shymkent', description: 'Развитие гибкости и релаксация', duration: '60 мин', level: 'Все уровни', emoji: '🧘', price: 3000 },
                { name: 'Силовые тренировки', city: 'shymkent', description: 'Наращивание мышц и выносливость', duration: '90 мин', level: 'Средний+', emoji: '💪', price: 5000 },
                { name: 'Кардио', city: 'shymkent', description: 'Сжигание жира, здоровье сердца', duration: '45 мин', level: 'Средний', emoji: '🏃', price: 3500 },
                { name: 'Танцы', city: 'shymkent', description: 'Уроки различных стилей танцев', duration: '60 мин', level: 'Все уровни', emoji: '💃', price: 3500 },
                { name: 'Стрейчинг', city: 'shymkent', description: 'Глубокая растяжка мышц', duration: '45 мин', level: 'Все уровни', emoji: '🤸', price: 2500 },
                { name: 'MMA', city: 'shymkent', description: 'Смешанные боевые искусства', duration: '90 мин', level: 'Продвинутый', emoji: '🥋', price: 5500 }
            ];

            await Workout.insertMany(workoutsData);
            console.log('✓ Workouts initialized');
        }

    } catch (error) {
        console.error('Database initialization error:', error);
    }
}

mongoose.connection.once('open', initializeDatabase);

const PORT = process.env.PORT || 3000;
app.listen(PORT, () => {
    console.log(`
╔════════════════════════════════════════╗
║   FitnessPro Server Started            ║
║   Server: http://localhost:${PORT}     ║
║   API: http://localhost:${PORT}/api    ║
║   Environment: ${process.env.NODE_ENV || 'development'}       ║
╚════════════════════════════════════════╝
    `);
});

module.exports = app;