# OHANGARON NAZORAT — o'rnatish qo'llanmasi

Bu qo'llanma orqali platformani **dasturchisiz**, faqat brauzer orqali,
haqiqiy ishlaydigan holatga keltirasiz. Umumiy vaqt: ~30–45 daqiqa.

Ishlatiladigan bepul xizmatlar:
- **Supabase** — ma'lumotlar bazasi, login tizimi, fayl saqlash, real vaqtli yangilanish
- **GitHub** — kodni saqlash
- **Vercel** — saytni internetga chiqarish (bepul, avtomatik SSL bilan)

---

## 1-QADAM — Supabase loyihasini yaratish

1. https://supabase.com ga kiring, **Start your project** → GitHub yoki email bilan ro'yxatdan o'ting.
2. **New project** tugmasini bosing.
3. Nom bering: `ohangaron-nazorat`. Kuchli parol o'ylab toping va **saqlab qo'ying**.
4. Region: **Frankfurt (eu-central-1)** — Uzbekistonga eng yaqin variant.
5. **Create new project** — 1-2 daqiqa kutasiz.

## 2-QADAM — Ma'lumotlar bazasini sozlash

1. Chap menyudan **SQL Editor** → **New query**.
2. Ushbu loyihadagi `supabase-schema.sql` faylini to'liq oching, nusxa oling, shu joyga joylashtiring.
3. **RUN** tugmasini bosing. "Success" degan xabar chiqishi kerak.
4. Chap menyudan **Table Editor** ga o'ting — `facilities`, `profiles`, `issues` jadvallari va 10 ta maktab/bog'cha paydo bo'lganini tekshiring.

## 3-QADAM — Emailsiz tasdiqlashni o'chirish

1. Chap menyudan **Authentication** → **Providers** → **Email**.
2. **Confirm email** ni **OFF** qiling, saqlang.
   (Foydalanuvchi qo'shganingizda darhol kira olishi uchun.)

## 4-QADAM — Foydalanuvchilarni yaratish (rol avtomatik biriktiriladi)

**Authentication → Users → Add user → Create new user** oyna ochiladi.
Har bir hisob uchun email/parol bilan birga, pastroqda **"User Metadata"**
(yoki "Auto Confirm User" yonidagi qo'shimcha maydon) ga JSON kiriting —
2-qadamdagi SQL skript bazaga endi avtomatik trigger o'rnatgan, shuning
uchun `profiles` jadvaliga qo'lda yozish shart emas.

| Email | User Metadata (JSON) |
|---|---|
| bolim@ohangaron.uz | `{"role":"bolim","display_name":"Ohangaron tumani bo'limi"}` |
| boshqarma@ohangaron.uz | `{"role":"boshqarma","display_name":"Toshkent viloyati xalq ta'limi boshqarmasi"}` |
| vazirlik@ohangaron.uz | `{"role":"vazirlik","display_name":"Maktabgacha va maktab ta'limi vazirligi"}` |
| 16-maktab@ohangaron.uz | `{"role":"muassasa","facility_name":"16-maktab"}` |
| ...har bir maktab/bog'cha uchun shunday, `facility_name` ni mos ravishda o'zgartirib | |

> `facility_name` qiymati `facilities` jadvalidagi `name` ustuni bilan
> **aynan bir xil** yozilishi kerak (masalan `16-maktab`, `9-son bog'cha`).

> Ilovaga kirishda login maydoniga faqat `bolim`, `16-maktab` kabi yozsa ham
> bo'ladi — tizim avtomatik `@ohangaron.uz` qo'shadi.

Tekshirish: **Table Editor → profiles** jadvalida yaratgan har bir user uchun
qator paydo bo'lganini ko'rasiz — hech narsa qo'lda yozmadingiz.

## 5-QADAM — API kalitlarini olish

1. **Project Settings** (pastki chap, tishli g'ildirakcha) → **API**.
2. **Project URL** va **anon public** kalitni nusxalang.
3. Loyihadagi `src/supabaseClient.js` faylini oching, ikkala qiymatni joylashtiring:

```js
const SUPABASE_URL = "https://xxxxxxxx.supabase.co";
const SUPABASE_ANON_KEY = "eyJhbGci...";
```

## 6-QADAM — Kodni GitHub'ga yuklash (git buyruqlarisiz)

1. https://github.com → **New repository** → nom bering: `ohangaron-nazorat` → **Create**.
2. Yangi ochilgan sahifada **uploading an existing file** havolasini bosing.
3. Ushbu loyihadagi **barcha fayl va papkalarni** (`src/`, `public/` papkalari bilan birga) shu yerga tashlang.
4. **Commit changes**.

## 7-QADAM — Vercel orqali internetga chiqarish

1. https://vercel.com → GitHub hisobingiz bilan kiring.
2. **Add New... → Project** → GitHub'dagi `ohangaron-nazorat` repozitoriyasini tanlang.
3. Framework avtomatik **Vite** deb aniqlanadi — hech narsani o'zgartirmasdan **Deploy** bosing.
4. 1-2 daqiqadan so'ng `https://ohangaron-nazorat.vercel.app` manzili tayyor bo'ladi.

## 8-QADAM — (ixtiyoriy) O'z domeningizni ulash

Agar `ohangaron-edu.uz` kabi domeningiz bo'lsa: Vercel loyihasida
**Settings → Domains** → domeningizni kiriting → ko'rsatilgan DNS
sozlamalarini domen provayderingizda qo'shing.

## 9-QADAM — (ixtiyoriy) Telefonga ilova sifatida o'rnatish

Sayt PWA sifatida sozlangan — telefon brauzerida saytni oching, menyudan
**"Bosh ekranga qo'shish" / "Add to Home Screen"** ni tanlang. Ikonka va
nom (Ohangaron Nazorat) Telegram/WhatsApp kabi telefon ekraningizda paydo
bo'ladi.

---

## Tekshirish

Saytga kirib, yaratgan hisoblaringiz bilan login qiling:
- Maktab hisobi bilan rasmli muammo yuboring
- Bo'lim hisobi bilan boshqa qurilmada kiring — murojaat **darhol**,
  sahifani yangilamasdan, rasmi bilan birga paydo bo'lishi kerak

---

## IXTIYORIY: Telegram bildirishnoma

Yangi murojaat kelganda bo'lim xodimlariga Telegram guruhga avtomatik
xabar yuborish uchun `supabase/functions/notify-telegram/index.ts` fayli
tayyorlangan.

1. Telegram'da @BotFather orqali bot yarating, **token**ni oling.
2. Xodimlar guruhingizga botni qo'shing, guruh **chat_id**sini oling
   (masalan @userinfobot yordamida).
3. Supabase loyihangizda: **Edge Functions** bo'limiga o'ting →
   **Deploy a new function** → nomi `notify-telegram` → kodni joylashtiring.
4. **Project Settings → Edge Functions → Secrets** ga `TELEGRAM_BOT_TOKEN`
   va `TELEGRAM_CHAT_ID` qiymatlarini qo'shing.
5. **Database → Webhooks → Create a new hook**: jadval — `issues`,
   hodisa — `INSERT`, turi — **Edge Function**, funksiya — `notify-telegram`.

Shundan so'ng har safar maktab/bog'cha murojaat yuborganda, bo'lim
guruhiga zudlik bilan Telegram xabari keladi.

## Keyingi bosqichlar (xohlasangiz)

- **Boshqa tumanlar** — `facilities` jadvaliga `region` maydoni bilan
  yangi tuman/shahar muassasalarini qo'shish orqali kengaytiriladi.
- **Xodimlar uchun mobil push-bildirishnoma** — hozirgi Telegram integratsiyasi
  buning eng tez yo'li; to'liq native push kerak bo'lsa, alohida ishlab
  chiqish talab qilinadi.
