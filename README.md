# Planty

**Αλληλεπίδραση Ανθρώπου–Υπολογιστή · Ομάδα 38 · Γ΄ φάση (2026–2027)**

Λειτουργικό Android demo σε **Flutter** για τον ψηφιακό κήπο, την καταγραφή ποτίσματος, τις υπενθυμίσεις φροντίδας, τη μέτρηση φωτός (Lux, όπου υποστηρίζεται) και τον καιρό.

> **Πηγές απαιτήσεων:** Εκφώνηση της εργασίας και [τελικό Figma](https://www.figma.com/design/lodsQt0kDukvr3Q2K7CoGu/Planty?node-id=46-2). Τα issues αναλύουν τις ήδη σχεδιασμένες λειτουργίες — δεν προσθέτουμε features από άλλα projects. Προς το παρόν το repository περιέχει το backlog/README, όχι ακόμη τον κώδικα Flutter.

## Ροή εργασίας

Ακολουθούμε τα **Task 01 έως Task 36** με τη σειρά που φαίνονται παρακάτω. Ο αριθμός Task δείχνει τη σειρά υλοποίησης, ενώ το #issue είναι ο μόνιμος αριθμός του GitHub. Δεν είναι πάντα ίδιοι. Οι αναφορές # μέσα στα issues παραμένουν έγκυρες.

```text
01–09  Βάση εφαρμογής
          ↓
10–17  Λειτουργικός κήπος
          ↓
18–23  Φροντίδα και υπενθυμίσεις
          ↓
24–31  Υπόλοιπες λειτουργίες
          ↓
32–36  Έλεγχος και παράδοση
```

## Tasks με σειρά προτεραιότητας

### 1. Foundations — Βάση εφαρμογής

1. [Αρχικοποίηση Flutter project](https://github.com/dimitris-123/Planty/issues/1)
2. [Design tokens, typography και icons](https://github.com/dimitris-123/Planty/issues/2)
3. [Κουμπιά και πεδία εισόδου](https://github.com/dimitris-123/Planty/issues/3)
4. [Κάρτες και λίστες φυτών](https://github.com/dimitris-123/Planty/issues/4)
5. [Components φόρμας Add Plant](https://github.com/dimitris-123/Planty/issues/5)
6. [Κοινά σύνθετα widgets και navigation bars](https://github.com/dimitris-123/Planty/issues/7)
7. [Μοντέλα και σχήμα SQLite](https://github.com/dimitris-123/Planty/issues/8)
8. [CRUD φυτών και αρχικά δεδομένα](https://github.com/dimitris-123/Planty/issues/9)
9. [Κοινό app shell, tabs και routes](https://github.com/dimitris-123/Planty/issues/13)

### 2. Functional Garden — Λειτουργικός κήπος

10. [My Garden και πρώτη πραγματική λίστα φυτών](https://github.com/dimitris-123/Planty/issues/14)
11. [Add Plant: φόρμα, validation και αποθήκευση](https://github.com/dimitris-123/Planty/issues/16)
12. [All Plants, αναζήτηση και φίλτρα](https://github.com/dimitris-123/Planty/issues/15)
13. [Components Plant Details (media, κατάσταση, notes)](https://github.com/dimitris-123/Planty/issues/33)
14. [Πότισμα και ημερολόγιο φροντίδας](https://github.com/dimitris-123/Planty/issues/10)
15. [Plant Details και πραγματικό πότισμα](https://github.com/dimitris-123/Planty/issues/17)
16. [Edit Plant μέσα από την ίδια φόρμα](https://github.com/dimitris-123/Planty/issues/34)
17. [Προσθήκη και αποθήκευση σημείωσης φυτού](https://github.com/dimitris-123/Planty/issues/35)

### 3. Plant Care — Φροντίδα και υπενθυμίσεις

18. [Streak και weekly goal](https://github.com/dimitris-123/Planty/issues/11)
19. [Components φωτός και προγράμματος φροντίδας](https://github.com/dimitris-123/Planty/issues/6)
20. [Smart Watering: ημερολόγιο και εργασίες](https://github.com/dimitris-123/Planty/issues/23)
21. [Add Reminder: φόρμα και αποθήκευση](https://github.com/dimitris-123/Planty/issues/29)
22. [Τοπική συνεδρία και ρυθμίσεις](https://github.com/dimitris-123/Planty/issues/12)
23. [Τοπικές ειδοποιήσεις ποτίσματος](https://github.com/dimitris-123/Planty/issues/24)

### 4. Smart Features — Υπόλοιπες λειτουργίες

24. [Login screen και σύνδεση με την τοπική συνεδρία](https://github.com/dimitris-123/Planty/issues/27)
25. [Settings και logout](https://github.com/dimitris-123/Planty/issues/18)
26. [Φωτογραφίες από κάμερα/συλλογή](https://github.com/dimitris-123/Planty/issues/19)
27. [Απτική και ηχητική ανατροφοδότηση](https://github.com/dimitris-123/Planty/issues/20)
28. [Αισθητήρας φωτός και αποθήκευση μετρήσεων](https://github.com/dimitris-123/Planty/issues/21)
29. [Plant Light screen](https://github.com/dimitris-123/Planty/issues/22)
30. [WeatherService και προβολή καιρού](https://github.com/dimitris-123/Planty/issues/28)
31. [Σύνδεση Settings με daily summary, weather alerts και bell](https://github.com/dimitris-123/Planty/issues/30)

### 5. Final Delivery — Έλεγχος και παράδοση

32. [End-to-end λειτουργικοί έλεγχοι](https://github.com/dimitris-123/Planty/issues/25)
33. [Έλεγχος Android συσκευής, permissions και offline](https://github.com/dimitris-123/Planty/issues/36)
34. [Release APK και καθαρό ZIP](https://github.com/dimitris-123/Planty/issues/26)
35. [Τελικό README εγκατάστασης και χρήσης](https://github.com/dimitris-123/Planty/issues/31)
36. [Τελικός έλεγχος εκφώνησης και AI_USE.md](https://github.com/dimitris-123/Planty/issues/32)

**Πρώτο λειτουργικό demo:** Μετά το Task 11, η ροή My Garden → Add Plant → Save → επανεκκίνηση λειτουργεί με πραγματική αποθήκευση.

**Σημείωση:** Ο αρχικός έλεγχος συμβατότητας του αισθητήρα (Task 28) μπορεί να γίνει αμέσως μετά το Task 01. Η πλήρης υλοποίηση παραμένει στη σειρά του Task 28. Εργασίες χωρίς εκκρεμή προαπαιτούμενα μπορούν να εκτελούνται παράλληλα από τα μέλη.

**Labels:** UI, Database, Android, Priority, Testing. Η αριθμημένη σειρά των tasks είναι η βασική προτεραιότητα.

## Οργάνωση προόδου

**Todo → In Progress → Done**, χωρίς στήλη Review. Για έλεγχο αλλαγών χρησιμοποιούμε Pull Requests πριν από το merge. Το Projects Board είναι ξεχωριστό από το README και τα Issues.

Κάθε μικρό task περιλαμβάνει στόχο, **τι παραδίδεις**, **προαπαιτούμενα** και **έλεγχο ολοκλήρωσης**. Στόχος είναι να είναι ανεξάρτητο όσο γίνεται, με σαφή σύνδεση στα υπόλοιπα. Οι αναθέσεις στα μέλη αποφασίζονται στην πορεία. Τα labels δεν αλλάζουν τη σειρά των tasks ούτε το scope. Οι αποκλίσεις από την πρώτη φάση (badges, εγγραφή) και από το Final UI (Dark Mode) καταγράφονται ως περιορισμοί, εφόσον παραμένουν στην τελική υλοποίηση. Δεν προστίθενται νέες λειτουργίες για αυτές τις αποκλίσεις.

## Σύνδεσμοι Figma

- [Our Assets — Figma](https://www.figma.com/design/lodsQt0kDukvr3Q2K7CoGu/Planty?node-id=45-2)
- [Final UI — Figma](https://www.figma.com/design/lodsQt0kDukvr3Q2K7CoGu/Planty?node-id=46-2)
- [Prototype — Figma](https://www.figma.com/design/lodsQt0kDukvr3Q2K7CoGu/Planty?node-id=66-7)
- [Όλα τα Issues](https://github.com/dimitris-123/Planty/issues)

## Παράδοση

Η τελική Γ΄ φάση περιλαμβάνει λειτουργικό Flutter demo σε Android, πραγματική ενημέρωση/διατήρηση δεδομένων, **release APK, ZIP πηγαίου κώδικα και README**. Το `AI_USE.md` συντάσσεται όπου απαιτείται για χρήση AI· οι αποκλίσεις από Figma καταγράφονται. Αυτές οι ενέργειες είναι χωρισμένες στα [#25](https://github.com/dimitris-123/Planty/issues/25), [#36](https://github.com/dimitris-123/Planty/issues/36), [#26](https://github.com/dimitris-123/Planty/issues/26), [#31](https://github.com/dimitris-123/Planty/issues/31) και [#32](https://github.com/dimitris-123/Planty/issues/32).
