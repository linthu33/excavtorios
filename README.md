# ExcaUI — ExcaHub Flutter App

> စက်လည်ပတ်မှု POS + စက်ငှားရမ်းခြင်း (Excavator Rental Platform) Flutter Application။
> Backend (ExcaAPI — Node.js/MongoDB) နှင့် ချိတ်ဆက်အသုံးပြုပါသည်။

---

## 🧰 Tech Stack

| အစိတ်အပိုင်း | နည်းပညာ |
|---|---|
| UI | Flutter (Material) |
| State Management | flutter_bloc (Bloc + Cubit) |
| HTTP | http package + custom `apiClient` (headers auto-add) |
| Config | flutter_dotenv (`.env`) |
| Backend | ExcaAPI — `https://excava.techservices.trade` (deploy) သို့မဟုတ် local |

---

## 👥 Roles နှင့် Screen ခွဲခြင်း

Login အောင်မြင်လျှင် API ပြန်လာတဲ့ `user.role` အလိုက် Home screen ခွဲ၍ ဖွင့်သည်:

| Role | Home Screen | Screen များ |
|---|---|---|
| **owner** (စက်ပိုင်ရှင်) | `HomeTabScreen` (Bottom Nav ၆ ခု) | ပင်မ (Dashboard) / စက်အလုပ် (နေ့စဉ်မှတ်တမ်း) / စာရင်းများ (အရောင်း) / ငွေစာရင်း (လက်ကျန်) / ကုန်ကျစရိတ် (အဝယ်) / အစီရင်ခံစာ + စက်စီမံခန့်ခွဲမှု + Job Finder + Machine Detail + Monthly Report |
| **renter** (စက်ငှားသူ) | `RenterHomeScreen` (Bottom Nav ၃ ခု) | စက်ရှာရန် (Machine Browse) / ငှားရမ်းမှုများ (Bookings) / ပရိုဖိုင် + အလုပ်ရှာရန် (Job Finder FAB) |
| **admin / user** | owner လိုမျိုး | POS အပြည့်အစုံ |

Routing ဖိုင် — `lib/ui/login/login_screen.dart` (state `UserLoaded` ဖြစ်လျှင် `role == 'renter'` → RenterHomeScreen၊ အခြား → HomeTabScreen)။

---

## 🚀 Setup & Run

```bash
cd excaui

# ၁။ Dependencies ထည့်သွင်းရန်
flutter pub get

# ၂။ .env ဖိုင် (project root) — နမူနာ:
#    BASE_URL=http://localhost:3020        ← local backend ဆိုလျှင် (Android emulator က 10.0.2.2 သုံးရမည်)
#    BASE_URL=https://excava.techservices.trade   ← deploy လုပ်ထားသော server
#    X_SECRET_KEY=excavator123456789

# ၃။ Run
flutter run
```

⚠️ **Backend ကို ရှေးဦးစွာ run ထားရမည်** (`excaapi` folder တွင် `npm start`)။ မဟုတ်ပါက Login/စာရင်းများ မရပါ။

## 🧪 Static Analysis

```bash
flutter analyze
```

---

## 🔐 API ချိတ်ဆက်ပုံ (apiClient)

`lib/constant/api_client_config.dart` — global `apiClient` instance:

- Request **အားလုံးတွင်** auto headers —
  - `x-secret-key` ← `.env` ရှိ `X_SECRET_KEY`
  - `x-api-version: 1`
  - `Content-Type: application/json`
- Base URL — `lib/constant/appconfig.dart` → `.env` ရှိ `BASE_URL` + `/api`

Error body `{ "message": "..." }` ကို repos များမှ ဖြုတ်၍ မြန်မာလို SnackBar ပြပါသည်။

---

## 📁 Project Structure

```
excaui/lib/
├── main.dart                     # App entry (providers, theme, home: LoginScreen)
├── home_tab_screen.dart          # Owner ၆-tab POS Home
│
├── bloc/                         # State Management (မပြင်ရ — ရှိပြီး blocs)
│   ├── user/cubit/               # Login/Register/Logout (UserCubit)
│   ├── excavator/                # နေ့စဉ်မှတ်တမ်း bloc (Fetch/Create/Update/Delete)
│   ├── dsale/ / dpurchase/ / dbalance/   # POS စာရင်း blocs
│   ├── dashboard/cubit/          # DashboardCubit (fetchDashboard)
│   └── prebind/                  # PrebindCubit (dropdown data)
│
├── repo/                         # API calls (Repository pattern)
│   ├── user_repo.dart            # login / register (role ပါ)
│   ├── rental_repositories.dart  # MachineRepository + RentalRequestRepository
│   ├── excavator_repository.dart # /api/excavators (pagination)
│   ├── diesel_sale_repository.dart / diesel_purchase_repository.dart
│   ├── diesel_balance_repository.dart / dashboard_repository.dart
│   └── prebind_repo.dart
│
├── models/                       # API response models (fromJson)
│   ├── user_model.dart / rental_models.dart (MachineItem, RentalRequestItem)
│   ├── excavator_res_model.dart / diesel_*.dart
│   ├── dashboard_model.dart / prebind_res_model.dart / pagination_model.dart
│
├── constant/
│   ├── appconfig.dart            # BASE_URL / API key (dotenv)
│   └── api_client_config.dart    # global apiClient (headers auto-add)
│
└── ui/
    ├── theme/exca_theme.dart     # ⭐ ExcaHub Theme (colors + widgets) — အောက်ပါ ဇယားကြည့်ပါ
    ├── login/                    # login_screen.dart, register_screen.dart (role ရွေးကတ်)
    ├── dashboard_page.dart       # Owner ပင်မ — stats + money summary + တောင်းခံချက် card
    ├── excavator/                # နေ့စဉ်မှတ်တမ်း list/create/edit/expandable card
    ├── disal/                    # ဒီဇယ်အရောင်း (sale list/create/edit)
    ├── purchase/                 # ဒီဇယ်အဝယ် (purchase list/create/edit)
    ├── dbalance/                 # ဒီဇယ်လက်ကျန် (balance list/create/edit)
    ├── owner/
    │   └── machine_manage_page.dart   # စက်စီမံခန့်ခွဲမှု (CRUD /api/machines)
    ├── renter/                   # renter_home_screen, machine_browse_page,
    │                             # renter_bookings_page, renter_profile_page
    └── excahub/                  # job_finder_page, machine_detail_page,
                                  # monthly_report_page, reports_page
```

---

## 🎨 ExcaHub Theme (`lib/ui/theme/exca_theme.dart`)

UI အားလုံးက **ဖိုင်တစ်ခုတည်းမှ** theme ယူသည် — အရောင်/widget အသစ် ထည့်ရင် ဒီနေရာမှာသာ ထည့်ပါ:

| Widget / အရောင် | အသုံးပြုပုံ |
|---|---|
| `ExcaColors.yellow` `0xFFF5C518` | Header, buttons, accents |
| `ExcaColors.navy` `0xFF121A2B` | Dark sections |
| `ExcaColors.income / expense / profit / pending` | ဝင်ငွေ (အစိမ်း) / ကုန်ကျ (အနီ) / အမြတ် (အပြာ) / စောင့်ဆိုင်း (လိမ္မော်) |
| `ExcaHubAppBar(title, subtitle)` | စာမျက်နှာ header (အဝါရောင်) |
| `ExcaCard` | အဖြူရောင် rounded card |
| `ExcaYellowCard` | အဝါရောင် info card |
| `ExcaYellowButton(label, onTap, icon)` | အဓိက action ခလုတ် |
| `ExcaIconBox / ExcaStatusPill / ExcaMonthBar` | Icon box / status badge / လရွေး bar |
| `excaMoney(num)` | ငွေ format (ထောင်စာ/သန်း စာဖြင့်) |

---

## 🔄 အဓိက Flow များ

### ၁။ Login / Register
- Register → role ရွေးကတ် (**စက်ပိုင်ရှင်** / **စက်ငှားသူ**) → `POST /api/users/register` (role ပါ)
- Login → `POST /api/users/login` → `role` အလိုက် Home ခွဲဝေ
- Logout → `UserCubit.logout()` → `LoginScreen`

### ၂။ Owner POS (blocs ဖြင့်)
- Dashboard — `DashboardCubit.fetchDashboard()` → `GET /api/dashboard`
- နေ့စဉ်မှတ်တမ်း — `ExcavatorBloc` (pagination + search + filter chips: အားလုံး/ပေးပြီး/အကြွေးကျန်/စရိတ်ပါ/မှတ်ချက်ရှိ)
- အရောင်း/အဝယ်/လက်ကျန် — `DsaleBloc / DpurchaseBloc / DbalanceBloc`
- **စက်စီမံခန့်ခွဲမှု** — `MachineRepository` (create/update/delete `/api/machines`) + FAB "စက်အသစ်"
- **တောင်းခံချက် card** — `RentalRequestRepository.fetchAllRequests()` → ငှားရမ်းသူ၏ message များ + အတည်ပြု/ငြင်းပယ် (`PATCH /:id/status`)

### ၃။ Renter (FutureBuilder + repositories ဖြင့် — bloc မဟုတ်)
- **စက်ရှာရန်** — `GET /api/machines` → search + status filter → **ငှားရမ်းမည်** dialog (စတင်/ပြန်အပ်ရက် → ခန့်မှန်းကုန်ကျ = ရက် × rate_per_day) → `POST /api/rentalrequests`
- **ငှားရမ်းမှုများ** — `GET /api/rentalrequests?renter_id=` → status pill + pending ကို ကိုယ်တိုင်ဖျက်သိမ်း
- Tab ပြန်ကူးလျှင် **အလိုအလျောက် refresh** ဖြစ်သည် (Owner စက်အသစ် ချက်ချင်းမြင်ရန်)

### ၄။ ငှားရမ်းခြင်း Lifecycle
```
Renter တောင်းခံ (pending) → Owner အတည်ပြု/ငြင်းပယ် (approved/rejected)
→ အလုပ်လုပ် (Owner POS မှတ်တမ်း) → ပြီးဆုံး (completed) / Renter ဖျက် (cancelled)
```

---

## ⚠️ သတိပြုရန် မှတ်ချက်များ

1. **bloc logic မပြင်ပါနဲ့** — ရှိပြီး blocs (Excavator/Dsale/Dpurchase/Dbalance/Dashboard/Prebind/User) ကို မထိပါနဲ့။ Feature အသစ်ဆိုလျှင် **Repository + FutureBuilder** pattern သုံးပါ။
2. **Backend version ကိုက်ရမည်** — machine fields အသစ် (rate_per_day စသည်) / rentalrequests route များအတွက် backend ကို နောက်ဆုံး version နှင့် run ရမည်။
3. **Android emulator** မှာ local backend ကို ချိတ်ရင် `BASE_URL=http://10.0.2.2:3020` သုံးပါ (`localhost` မဟုတ်)။
4. Demo/Static data — `job_finder_page` / `monthly_report_page` / `reports_page` / `machine_detail_page` တွေက demo data ဖြစ်ပြီး bloc မချိတ်ရသေးပါ (Phase ၂)။

---

## 📄 ဆက်စပ်ဖိုင်များ

- Backend API README — [`../excaapi/README.md`](../excaapi/README.md)
- Functional Requirements (မြန်မာလို အပြည့်အစုံ) — [`../docs/functional_requirements.md`](../docs/functional_requirements.md)
