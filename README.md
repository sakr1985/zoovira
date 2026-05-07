# 🐾 Zoovira Platform

> منصة خدمات الحيوانات الأليفة — السعودية  
> https://zoovira.com

---

## 📁 هيكل المشروع

```
zoovira-platform/
├── frontend/          ← React.js  → يُنشر على Vercel
├── backend/           ← Node.js   → يُنشر على Railway
├── database/          ← PostgreSQL Schema
├── devops/            ← Docker + Nginx
├── docs/              ← التوثيق
├── scripts/           ← النسخ الاحتياطي
└── legal/             ← الوثائق القانونية
```

---

## 🚀 نشر Frontend على Vercel

1. اذهب إلى [vercel.com/new](https://vercel.com/new)
2. اختر هذا الـ Repository
3. **⚠️ مهم — إعدادات Vercel:**

| الإعداد | القيمة |
|---------|--------|
| Framework Preset | Create React App |
| **Root Directory** | **`frontend`** |
| Build Command | `npm run build` |
| Output Directory | `build` |
| Install Command | `npm install` |

4. أضف متغيرات البيئة:
```
REACT_APP_API_URL = https://your-backend.railway.app/api
```

---

## 🚀 نشر Backend على Railway

1. اذهب إلى [railway.app](https://railway.app)
2. New Project → Deploy from GitHub
3. **Root Directory:** `backend`
4. أضف PostgreSQL + Redis
5. أضف متغيرات البيئة من `backend/.env.example`

---

## 💻 تشغيل محلي

```bash
# Backend
cd backend
npm install
cp .env.example .env
# عدّل .env
npm run dev

# Frontend (terminal جديد)
cd frontend
npm install
npm start
```

---

## 🔑 متغيرات البيئة المهمة

انظر: `backend/.env.example` و `frontend/.env.example`

---

## 📞 التواصل

- الموقع: https://zoovira.com
- البريد: support@zoovira.com
