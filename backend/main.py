from fastapi import FastAPI, HTTPException
from fastapi.middleware.cors import CORSMiddleware
from pydantic import BaseModel
from typing import List, Optional
import sqlite3
from datetime import datetime

app = FastAPI()

# السماح بالاتصال من Flutter
app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

# الاتصال بقاعدة البيانات
def get_db():
    conn = sqlite3.connect('hospital.db')
    conn.row_factory = sqlite3.Row
    return conn

# إنشاء الجداول
def init_db():
    conn = get_db()
    cursor = conn.cursor()
    
    # جدول المستخدمين
    cursor.execute('''
        CREATE TABLE IF NOT EXISTS users (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            name TEXT NOT NULL,
            phone TEXT NOT NULL,
            email TEXT UNIQUE NOT NULL,
            password TEXT NOT NULL,
            dob TEXT NOT NULL
        )
    ''')
    
    # جدول الأطباء
    cursor.execute('''
        CREATE TABLE IF NOT EXISTS doctors (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            name TEXT NOT NULL,
            specialty TEXT NOT NULL,
            working_hours TEXT NOT NULL,
            rating REAL NOT NULL
        )
    ''')
    
    # جدول المواعيد
    cursor.execute('''
        CREATE TABLE IF NOT EXISTS appointments (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            doctor_name TEXT NOT NULL,
            specialty TEXT NOT NULL,
            time TEXT NOT NULL,
            date TEXT NOT NULL,
            patient_name TEXT NOT NULL,
            phone TEXT NOT NULL,
            user_id INTEGER,
            FOREIGN KEY (user_id) REFERENCES users (id)
        )
    ''')
    
    # جدول الإشعارات
    cursor.execute('''
        CREATE TABLE IF NOT EXISTS notifications (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            title TEXT NOT NULL,
            body TEXT NOT NULL,
            timestamp TEXT NOT NULL,
            user_id INTEGER,
            FOREIGN KEY (user_id) REFERENCES users (id)
        )
    ''')
    
    # جدول المراجعات
    cursor.execute('''
        CREATE TABLE IF NOT EXISTS reviews (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            doctor_name TEXT NOT NULL,
            date TEXT NOT NULL,
            time TEXT NOT NULL,
            user_id INTEGER,
            FOREIGN KEY (user_id) REFERENCES users (id)
        )
    ''')
    
    # إضافة أطباء تجريبيين
    cursor.execute("SELECT COUNT(*) FROM doctors")
    if cursor.fetchone()[0] == 0:
        doctors = [
            ('محمد الخالد', 'جراحة قلبية', '9:00-17:00', 4.5),
            ('سارة أحمد', 'أمراض جلدية', '10:00-18:00', 4.8),
            ('علي حسن', 'طب أطفال', '8:00-16:00', 4.3),
            ('ليلى خالد', 'عيون', '9:00-15:00', 4.7),
            ('أحمد زيد', 'أنف وأذن وحنجرة', '10:00-17:00', 4.6),
            ('نورا سامي', 'عظام', '9:00-16:00', 4.4),
            ('فاطمة عمر', 'نسائية وتوليد', '8:00-15:00', 4.9),
            ('خالد ياسر', 'باطنية', '10:00-18:00', 4.2),
            ('ريماس علي', 'أسنان', '9:00-17:00', 4.5),
            ('يوسف محمود', 'جراحة عامة', '8:00-16:00', 4.6),
        ]
        cursor.executemany('INSERT INTO doctors (name, specialty, working_hours, rating) VALUES (?, ?, ?, ?)', doctors)
    
    conn.commit()
    conn.close()

init_db()

# Models
class User(BaseModel):
    name: str
    phone: str
    email: str
    password: str
    dob: str

class UserLogin(BaseModel):
    email: str
    password: str

class Appointment(BaseModel):
    doctor_name: str
    specialty: str
    time: str
    date: str
    patient_name: str
    phone: str
    user_id: Optional[int] = None

class Notification(BaseModel):
    title: str
    body: str
    user_id: Optional[int] = None

class Review(BaseModel):
    doctor_name: str
    date: str
    time: str
    user_id: Optional[int] = None

# Routes

@app.get("/")
def read_root():
    return {"message": "Hospital Booking API"}

# Auth Routes
@app.post("/signup")
def signup(user: User):
    conn = get_db()
    cursor = conn.cursor()
    
    try:
        cursor.execute('''
            INSERT INTO users (name, phone, email, password, dob)
            VALUES (?, ?, ?, ?, ?)
        ''', (user.name, user.phone, user.email, user.password, user.dob))
        
        conn.commit()
        user_id = cursor.lastrowid
        
        cursor.execute('SELECT * FROM users WHERE id = ?', (user_id,))
        new_user = dict(cursor.fetchone())
        
        conn.close()
        return {"message": "تم التسجيل بنجاح", "user": new_user}
    except sqlite3.IntegrityError:
        conn.close()
        raise HTTPException(status_code=400, detail="البريد الإلكتروني مستخدم مسبقاً")

@app.post("/login")
def login(user_login: UserLogin):
    conn = get_db()
    cursor = conn.cursor()
    
    cursor.execute('SELECT * FROM users WHERE email = ? AND password = ?', 
                   (user_login.email, user_login.password))
    user = cursor.fetchone()
    
    conn.close()
    
    if user:
        return {"message": "تسجيل دخول ناجح", "user": dict(user)}
    else:
        raise HTTPException(status_code=401, detail="البريد الإلكتروني أو كلمة المرور غير صحيحة")

@app.put("/users/{user_id}")
def update_user(user_id: int, user: User):
    conn = get_db()
    cursor = conn.cursor()
    
    cursor.execute('''
        UPDATE users 
        SET name = ?, phone = ?, email = ?, password = ?, dob = ?
        WHERE id = ?
    ''', (user.name, user.phone, user.email, user.password, user.dob, user_id))
    
    conn.commit()
    
    cursor.execute('SELECT * FROM users WHERE id = ?', (user_id,))
    updated_user = dict(cursor.fetchone())
    
    conn.close()
    return {"message": "تم التحديث بنجاح", "user": updated_user}

# Doctors Routes
@app.get("/doctors")
def get_doctors():
    conn = get_db()
    cursor = conn.cursor()
    
    cursor.execute('SELECT * FROM doctors')
    doctors = [dict(row) for row in cursor.fetchall()]
    
    conn.close()
    return {"doctors": doctors}

@app.get("/doctors/{specialty}")
def get_doctors_by_specialty(specialty: str):
    conn = get_db()
    cursor = conn.cursor()
    
    cursor.execute('SELECT * FROM doctors WHERE specialty = ?', (specialty,))
    doctors = [dict(row) for row in cursor.fetchall()]
    
    conn.close()
    return {"doctors": doctors}

# Appointments Routes
@app.post("/appointments")
def create_appointment(appointment: Appointment):
    conn = get_db()
    cursor = conn.cursor()
    
    cursor.execute('''
        INSERT INTO appointments (doctor_name, specialty, time, date, patient_name, phone, user_id)
        VALUES (?, ?, ?, ?, ?, ?, ?)
    ''', (appointment.doctor_name, appointment.specialty, appointment.time, 
          appointment.date, appointment.patient_name, appointment.phone, appointment.user_id))
    
    conn.commit()
    appointment_id = cursor.lastrowid
    conn.close()
    
    return {"message": "تم حجز الموعد بنجاح", "appointment_id": appointment_id}

@app.get("/appointments/{user_id}")
def get_appointments(user_id: int):
    conn = get_db()
    cursor = conn.cursor()
    
    cursor.execute('SELECT * FROM appointments WHERE user_id = ?', (user_id,))
    appointments = [dict(row) for row in cursor.fetchall()]
    
    conn.close()
    return {"appointments": appointments}

# Notifications Routes
@app.post("/notifications")
def create_notification(notification: Notification):
    conn = get_db()
    cursor = conn.cursor()
    
    timestamp = datetime.now().strftime("%Y-%m-%d %H:%M:%S")
    
    cursor.execute('''
        INSERT INTO notifications (title, body, timestamp, user_id)
        VALUES (?, ?, ?, ?)
    ''', (notification.title, notification.body, timestamp, notification.user_id))
    
    conn.commit()
    conn.close()
    
    return {"message": "تم إضافة الإشعار"}

@app.get("/notifications/{user_id}")
def get_notifications(user_id: int):
    conn = get_db()
    cursor = conn.cursor()
    
    cursor.execute('SELECT * FROM notifications WHERE user_id = ? ORDER BY id DESC', (user_id,))
    notifications = [dict(row) for row in cursor.fetchall()]
    
    conn.close()
    return {"notifications": notifications}

# Reviews Routes
@app.post("/reviews")
def create_review(review: Review):
    conn = get_db()
    cursor = conn.cursor()
    
    cursor.execute('''
        INSERT INTO reviews (doctor_name, date, time, user_id)
        VALUES (?, ?, ?, ?)
    ''', (review.doctor_name, review.date, review.time, review.user_id))
    
    conn.commit()
    conn.close()
    
    return {"message": "تم إضافة المراجعة"}

@app.get("/reviews/{user_id}")
def get_reviews(user_id: int):
    conn = get_db()
    cursor = conn.cursor()
    
    cursor.execute('SELECT * FROM reviews WHERE user_id = ?', (user_id,))
    reviews = [dict(row) for row in cursor.fetchall()]
    
    conn.close()
    return {"reviews": reviews}

if __name__ == "__main__":
    import uvicorn
    uvicorn.run(app, host="0.0.0.0", port=8000)