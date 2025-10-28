# cPanel mein DNS TXT Records Kaise Add Karein (Hindi Guide)

## 🎯 Yeh Guide Kis Liye Hai?

Email junk mein ja rahe hain. **cybaemtech.com domain verify** karne ke liye Resend ke DNS records add karne hain.

---

## 📋 STEP-BY-STEP: cPanel Zone Editor

### **STEP 1: cPanel Login**

1. Browser mein apna cPanel URL kholo
   - Example: `https://yourdomain.com/cpanel` ya
   - `https://server-ip-address:2083`
2. **Username** aur **Password** dalo
3. **Login** karo

---

### **STEP 2: Zone Editor Dhundo**

1. cPanel dashboard mein **search box** dikhega (top right)
2. Type karo: **"Zone Editor"**
3. Ya **"Domains"** section mein dhundo
4. **"Zone Editor"** par click karo

```
┌────────────────────────────────────┐
│  cPanel Search: [Zone Editor]  🔍 │
└────────────────────────────────────┘
                ↓
        ┌──────────────┐
        │ Zone Editor  │ ← Click Here
        └──────────────┘
```

---

### **STEP 3: Domain Select Karo**

1. Zone Editor page open hoga
2. Domains ki list dikhegi
3. **"cybaemtech.com"** dhundo
4. Uske saamne **"Manage"** button par click karo

```
┌─────────────────────────────────────────┐
│ Domain              Action              │
├─────────────────────────────────────────┤
│ cybaemtech.com      [Manage]  ← Click   │
└─────────────────────────────────────────┘
```

---

### **STEP 4: TXT Record Add Karo**

1. **"+ Add Record"** button dikhega
2. Uske saamne **dropdown arrow (▼)** par click karo
3. **"Add TXT Record"** select karo

```
┌────────────────────────────┐
│  + Add Record  ▼           │
│  ├─ Add A Record           │
│  ├─ Add CNAME Record       │
│  ├─ Add TXT Record  ← Click│
│  └─ Add MX Record          │
└────────────────────────────┘
```

---

### **STEP 5: Record Details Bharo (Record 1: SPF)**

Form dikhega in 4 fields ke saath:

#### **Field 1: Name**
```
Name: @
```
Ya
```
Name: cybaemtech.com
```
*(Dono same hain for root domain)*

#### **Field 2: TTL**
```
TTL: 14400
```
*(Default rakho, change mat karo)*

#### **Field 3: Type**
```
Type: TXT
```
*(Already selected hoga)*

#### **Field 4: Record / Value**

**Resend dashboard se copy karo SPF record:**
```
Record: v=spf1 include:_spf.resend.com ~all
```

#### **Example Form:**
```
┌──────────────────────────────────────────┐
│ Name:   [@                          ]    │
│ TTL:    [14400                      ]    │
│ Type:   [TXT                        ]    │
│ Record: [v=spf1 include:_spf.resend.com ~all] │
│                                          │
│         [Add Record] [Cancel]            │
└──────────────────────────────────────────┘
```

5. **"Add Record"** ya **"Save"** button par click karo
6. ✅ Success message dikhega

---

### **STEP 6: Record Details Bharo (Record 2: DKIM)**

Phir se **"+ Add Record"** → **"Add TXT Record"** click karo

#### **Field 1: Name**
```
Name: resend._domainkey
```
*(Exactly aise hi likhna hai! Typo mat karna)*

#### **Field 2: TTL**
```
TTL: 14400
```

#### **Field 3: Type**
```
Type: TXT
```

#### **Field 4: Record / Value**

**Resend dashboard se copy karo DKIM record (long value):**
```
Record: v=DKIM1; k=rsa; p=MIGfMA0GCSqGSIb3DQEBAQUAA4GNADCBiQKBgQC...
```
*(Yeh bahut long hoga, pura copy paste karo!)*

#### **Example Form:**
```
┌──────────────────────────────────────────┐
│ Name:   [resend._domainkey          ]    │
│ TTL:    [14400                      ]    │
│ Type:   [TXT                        ]    │
│ Record: [v=DKIM1; k=rsa; p=MIGfMA0...   │
│         (long value)                ]    │
│         [Add Record] [Cancel]            │
└──────────────────────────────────────────┘
```

5. **"Add Record"** button par click karo
6. ✅ Success message dikhega

---

### **STEP 7: Record Details Bharo (Record 3: DMARC)**

Ek aur baar **"+ Add Record"** → **"Add TXT Record"** click karo

#### **Field 1: Name**
```
Name: _dmarc
```

#### **Field 2: TTL**
```
TTL: 14400
```

#### **Field 3: Type**
```
Type: TXT
```

#### **Field 4: Record / Value**
```
Record: v=DMARC1; p=none;
```

#### **Example Form:**
```
┌──────────────────────────────────────────┐
│ Name:   [_dmarc                     ]    │
│ TTL:    [14400                      ]    │
│ Type:   [TXT                        ]    │
│ Record: [v=DMARC1; p=none;          ]    │
│                                          │
│         [Add Record] [Cancel]            │
└──────────────────────────────────────────┘
```

5. **"Add Record"** button par click karo
6. ✅ Done!

---

## ✅ VERIFICATION: Sahi Add Hua Ya Nahi?

Zone Editor mein **existing records** dikhenge:

```
┌────────────────────────────────────────────────────────┐
│ Name                    Type    Value                  │
├────────────────────────────────────────────────────────┤
│ @                       TXT     v=spf1 include:_spf... │
│ resend._domainkey       TXT     v=DKIM1; k=rsa; p=...  │
│ _dmarc                  TXT     v=DMARC1; p=none;      │
└────────────────────────────────────────────────────────┘
```

Agar **teeno records dikhai de rahe hain**, matlab **SUCCESS!** ✅

---

## ⏰ WAIT TIME: DNS Propagation

DNS records add karne ke baad:

- **Minimum wait:** 5-10 minutes
- **Maximum wait:** 30-60 minutes (sometimes up to 24 hours)
- **Best practice:** 15 minutes wait karo, phir verify try karo

**Kya karein wait karte time:**
- ☕ Chai piyo
- 📱 Kuch aur kaam karo
- ⏰ 10-15 minutes timer set karo

---

## 🔄 NEXT STEP: Resend Mein Verify

DNS records add karne ke **15 minutes BAAD:**

1. Resend dashboard kholo: https://resend.com/domains
2. **"cybaemtech.com"** ke saamne **"Verify"** button dikhega
3. Click karo **"Verify"**
4. Agar sab sahi hai to **"Verified ✅"** status dikhega

**Agar verify nahi hua:**
- Records double check karo (typos?)
- 30 minutes aur wait karo
- Phir se verify try karo

---

## ❌ COMMON ERRORS & FIXES:

### **Error 1: "Record already exists"**
**Fix:** Purana record pehle delete karo, phir naya add karo

### **Error 2: "Invalid format"**
**Fix:** Value mein extra spaces nahi hone chahiye, clean copy paste karo

### **Error 3: Name field "not found"**
**Fix:** Name field exactly likhna hai:
- `@` (for SPF)
- `resend._domainkey` (for DKIM)
- `_dmarc` (for DMARC)

### **Error 4: TTL too low/high**
**Fix:** Default 14400 rakho, change mat karo

---

## 📞 STUCK? Help Chahiye?

Agar kisi step par problem aa rahi hai:

1. **Screenshot lo** apne cPanel Zone Editor ka
2. **Batao** kis record par stuck ho (SPF, DKIM, ya DMARC)
3. Main **exactly guide karunga**

---

## 🎯 QUICK CHECKLIST:

- [ ] cPanel login kiya
- [ ] Zone Editor khola
- [ ] cybaemtech.com select kiya
- [ ] Record 1 (SPF) add kiya: `@` with `v=spf1...`
- [ ] Record 2 (DKIM) add kiya: `resend._domainkey` with long value
- [ ] Record 3 (DMARC) add kiya: `_dmarc` with `v=DMARC1...`
- [ ] Teeno records verify kiye (list mein dikhe)
- [ ] 15 minutes wait kiya
- [ ] Resend dashboard mein verify kiya

---

## 🎉 SUCCESS KE BAAD:

Jab domain **verified** ho jayega:

1. ✅ Mujhe batao (I'll update the code)
2. ✅ Emails `noreply@cybaemtech.com` se jayenge
3. ✅ **INBOX mein land honge** (junk nahi)
4. ✅ Sabko emails jayenge (Ganesh, Sujay, everyone!)

**Domain verify karne ke baad mujhe batana zaroor! Main code update kar dunga.** 🚀
