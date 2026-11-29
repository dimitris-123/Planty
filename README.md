# Planty

**Αλληλεπίδραση Ανθρώπου–Υπολογιστή · Ομάδα 38 · Γ΄ φάση (2026–2027)**

Λειτουργικό Android demo σε **Flutter** για τον ψηφιακό κήπο, την καταγραφή ποτίσματος, τις υπενθυμίσεις φροντίδας, τη μέτρηση φωτός (Lux, όπου υποστηρίζεται) και τον καιρό.

> **Πηγές απαιτήσεων:** Εκφώνηση της εργασίας και [τελικό Figma](https://www.figma.com/design/lodsQt0kDukvr3Q2K7CoGu/Planty?node-id=46-2). Τα issues αναλύουν τις ήδη σχεδιασμένες λειτουργίες — δεν προσθέτουμε features από άλλα projects. Προς το παρόν το repository περιέχει το backlog/README, όχι ακόμη τον κώδικα Flutter.

## Πρώτος στόχος: λειτουργικό My Garden

Δεν χρειάζεται να ολοκληρωθούν πρώτα όλες οι οθόνες, οι αισθητήρες ή το login. Δημιουργούμε νωρίς έναν πλήρη μικρό κύκλο χρήσης:

```text
Flutter setup (#1–2)
      |
      +--> Βασικά widgets (#3–5, #7) --> AppShell / routes (#13)
      |                                        |
      +--> SQLite + φυτά (#8–9) --------------+
                                               |
                                 My Garden (#14) + Add Plant (#16)
                                               |
                          Save --> εμφάνιση στη λίστα --> restart
```

**Πρώτο λειτουργικό αποτέλεσμα:** My Garden → Add Plant → Save → το νέο φυτό εμφανίζεται στην αρχική και παραμένει μετά από επανεκκίνηση.

Τα #14 και #16 μπορούν να υλοποιούνται παράλληλα: το #14 ελέγχει την αρχική ανεξάρτητα, ενώ το #16 ελέγχει τη συνολική ροή όταν συνδεθούν. Το #13 είναι αρχικά η πλοήγηση **χωρίς login**· το login συνδέεται αργότερα στο #27. Τα streak, ποτίσματα, καιρός και αισθητήρας προστίθενται στα επόμενα βήματα.

## Πλήρης ροή εργασίας

```text
1. Flutter + Figma theme (#1–2)
             |
2. Κοινά widgets (#3–7, #33)         3. SQLite / φυτά (#8–9)
             \                                /
              \                              /
               --> Shell (#13) + Garden (#14) + Add (#16)
                                  |
              +-------------------+------------------+
              |                   |                  |
          All Plants          Care / Details      Light / Diary
           (#15)           (#10–11, #17)       (#21–23, #29)
              |                   |                  |
              +-------- Επιπλέον σύνδεση -------------+
                           (#12, #18–20, #24, #27–28, #30, #34–35)
                                  |
                           QA (#25, #36)
                                  |
                      APK (#26) → README (#31) → τελικό ZIP / έλεγχος (#32)
```

Οι αριθμοί είναι **IDs των issues**, όχι απόλυτη χρονική σειρά. Κάθε issue έχει τα δικά του προαπαιτούμενα. Εργασίες χωρίς κοινές εκκρεμείς εξαρτήσεις μπορούν να γίνονται παράλληλα στα 3 μέλη.

## Milestones — σειρά λειτουργικών αποτελεσμάτων

Τα πέντε milestones ομαδοποιούν αποκλειστικά τα υπάρχοντα 36 issues. Δεν προσθέτουν λειτουργίες, παραδοτέα ή νέες προθεσμίες. Η σειρά δεν εμποδίζει παράλληλη εργασία όταν έχουν καλυφθεί τα προαπαιτούμενα.

| Milestone | Issues | Κριτήριο ολοκλήρωσης |
| --- | --- | --- |
| 1 — Foundations | #1–#7, #8, #9, #13, #33 | Flutter, κοινό theme/components, SQLite, κοινό state και βασική πλοήγηση. |
| 2 — Functional Garden | #14–#16, #34, #35 | Προσθήκη, προβολή, αναζήτηση, επεξεργασία και σημειώσεις με persistence. Τα #34–#35 ολοκληρώνονται όταν είναι διαθέσιμο το #17. |
| 3 — Plant Care | #10, #11, #17, #23, #24, #29 | Πότισμα, ημερολόγιο, πραγματικό streak/weekly progress και υπενθυμίσεις. |
| 4 — Smart Features | #12, #18–#22, #27, #28, #30 | Τοπική συνεδρία, ρυθμίσεις, φωτογραφίες, ανάδραση, φως και καιρός. Το #12 μπορεί να προηγηθεί του #24. |
| 5 — Final Delivery | #25, #26, #31, #32, #36 | Ελεγμένο demo, APK, README και τελικό ZIP. |

**Labels:** [UI](https://github.com/dimitris-123/Planty/labels/UI) (οθόνες/components), [Database](https://github.com/dimitris-123/Planty/labels/Database) (δεδομένα/state), [Android](https://github.com/dimitris-123/Planty/labels/Android) (συσκευή/διασυνδέσεις), [Priority](https://github.com/dimitris-123/Planty/labels/Priority) (κρίσιμη σειρά και κίνδυνοι), [Testing](https://github.com/dimitris-123/Planty/labels/Testing) (έλεγχος/παράδοση). Ένα issue μπορεί να έχει περισσότερα labels. Priority δεν σημαίνει ότι τα υπόλοιπα είναι προαιρετικά.

**Σημεία συντονισμού:** Το #14 κλείνει με πραγματική λίστα/πλήθος· το #16 επιβεβαιώνει τη συνολική ροή Save → ανανέωση → restart μαζί με #14. Το #10 αποτελεί την κοινή πηγή λογικής ποτίσματος για Home/Details/Diary. Η δοκιμή αισθητήρα του #21 ξεκινά νωρίς μετά το #1, ενώ οι έλεγχοι Android γίνονται σταδιακά και συγκεντρώνονται στο #36. Στο #26 δημιουργείται το release APK και προετοιμάζεται το ZIP, το #31 ολοκληρώνει το README και το #32 ανανεώνει το τελικό ZIP με την τεκμηρίωση και το AI_USE.md όπου απαιτείται.

## Ομάδες εργασιών

### Α. Βάση Flutter

Εκκίνηση σε Android και κοινό theme.

- [#1 — Αρχικοποίηση Flutter project](https://github.com/dimitris-123/Planty/issues/1)
- [#2 — Design tokens, typography και icons](https://github.com/dimitris-123/Planty/issues/2)

### Β. Components από το Figma

Μικρά widgets που χρησιμοποιούν οι οθόνες, χωρίς δική τους λογική βάσης.

- [#3 — Κουμπιά και πεδία εισόδου](https://github.com/dimitris-123/Planty/issues/3)
- [#4 — Κάρτες και λίστες φυτών](https://github.com/dimitris-123/Planty/issues/4)
- [#5 — Components φόρμας Add Plant](https://github.com/dimitris-123/Planty/issues/5)
- [#6 — Components φωτός και προγράμματος φροντίδας](https://github.com/dimitris-123/Planty/issues/6)
- [#7 — Κοινά σύνθετα widgets και navigation bars](https://github.com/dimitris-123/Planty/issues/7)
- [#33 — Components Plant Details (media, κατάσταση, notes)](https://github.com/dimitris-123/Planty/issues/33)

### Γ. Δεδομένα και λογική

SQLite, διαχείριση φυτών, φροντίδα, streak και τοπική demo συνεδρία.

- [#8 — Μοντέλα και σχήμα SQLite](https://github.com/dimitris-123/Planty/issues/8)
- [#9 — CRUD φυτών και αρχικά δεδομένα](https://github.com/dimitris-123/Planty/issues/9)
- [#10 — Πότισμα και ημερολόγιο φροντίδας](https://github.com/dimitris-123/Planty/issues/10)
- [#11 — Streak και weekly goal](https://github.com/dimitris-123/Planty/issues/11)
- [#12 — Τοπική συνεδρία και ρυθμίσεις](https://github.com/dimitris-123/Planty/issues/12)

### Δ. Οθόνες και πλοήγηση

Πρώτα το λειτουργικό Garden/Add Plant, έπειτα πλήρεις οθόνες, Login και Add Reminder.

- [#13 — Κοινό app shell, tabs και routes](https://github.com/dimitris-123/Planty/issues/13)
- [#14 — My Garden και πρώτη πραγματική λίστα φυτών](https://github.com/dimitris-123/Planty/issues/14)
- [#16 — Add Plant: φόρμα, validation και αποθήκευση](https://github.com/dimitris-123/Planty/issues/16)
- [#15 — All Plants, αναζήτηση και φίλτρα](https://github.com/dimitris-123/Planty/issues/15)
- [#17 — Plant Details και πραγματικό πότισμα](https://github.com/dimitris-123/Planty/issues/17)
- [#34 — Edit Plant μέσα από την ίδια φόρμα](https://github.com/dimitris-123/Planty/issues/34)
- [#35 — Προσθήκη και αποθήκευση σημείωσης φυτού](https://github.com/dimitris-123/Planty/issues/35)
- [#18 — Settings και logout](https://github.com/dimitris-123/Planty/issues/18)
- [#27 — Login screen και σύνδεση με την τοπική συνεδρία](https://github.com/dimitris-123/Planty/issues/27)
- [#29 — Add Reminder: φόρμα και αποθήκευση](https://github.com/dimitris-123/Planty/issues/29)

### Ε. Android και διασυνδέσεις

Κάμερα, haptic/ήχος, αισθητήρας Lux, ημερολόγιο, καιρός, ειδοποιήσεις.

- [#19 — Φωτογραφίες από κάμερα/συλλογή](https://github.com/dimitris-123/Planty/issues/19)
- [#20 — Απτική και ηχητική ανατροφοδότηση](https://github.com/dimitris-123/Planty/issues/20)
- [#21 — Αισθητήρας φωτός και αποθήκευση μετρήσεων](https://github.com/dimitris-123/Planty/issues/21)
- [#22 — Plant Light screen](https://github.com/dimitris-123/Planty/issues/22)
- [#23 — Smart Watering: ημερολόγιο και εργασίες](https://github.com/dimitris-123/Planty/issues/23)
- [#28 — WeatherService και προβολή καιρού](https://github.com/dimitris-123/Planty/issues/28)
- [#24 — Τοπικές ειδοποιήσεις ποτίσματος](https://github.com/dimitris-123/Planty/issues/24)
- [#30 — Σύνδεση Settings με daily summary, weather alerts και bell](https://github.com/dimitris-123/Planty/issues/30)

### ΣΤ. Έλεγχος και παράδοση

Λειτουργικοί έλεγχοι, συσκευή Android, APK/ZIP, README και τελική συμμόρφωση.

- [#25 — End-to-end λειτουργικοί έλεγχοι](https://github.com/dimitris-123/Planty/issues/25)
- [#36 — Έλεγχος Android συσκευής, permissions και offline](https://github.com/dimitris-123/Planty/issues/36)
- [#26 — Release APK και καθαρό ZIP](https://github.com/dimitris-123/Planty/issues/26)
- [#31 — Τελικό README εγκατάστασης και χρήσης](https://github.com/dimitris-123/Planty/issues/31)
- [#32 — Τελικός έλεγχος εκφώνησης και AI_USE.md](https://github.com/dimitris-123/Planty/issues/32)

## Οργάνωση προόδου

**Todo → In Progress → Done**, χωρίς στήλη Review. Για έλεγχο αλλαγών χρησιμοποιούμε Pull Requests πριν από το merge. Το Projects Board είναι ξεχωριστό από το README και τα Issues.

Κάθε μικρό task περιλαμβάνει στόχο, **τι παραδίδεις**, **προαπαιτούμενα** και **έλεγχο ολοκλήρωσης**. Στόχος είναι να είναι ανεξάρτητο όσο γίνεται, με σαφή σύνδεση στα υπόλοιπα. Οι αναθέσεις στα μέλη αποφασίζονται στην πορεία. Τα labels και τα milestones δεν αντικαθιστούν τα προαπαιτούμενα ούτε αλλάζουν το scope. Οι αποκλίσεις από την πρώτη φάση (badges, εγγραφή) και από το Final UI (Dark Mode) καταγράφονται ως περιορισμοί, εφόσον παραμένουν στην τελική υλοποίηση. Δεν προστίθενται νέες λειτουργίες για αυτές τις αποκλίσεις.

## Σύνδεσμοι Figma

- [Our Assets — Figma](https://www.figma.com/design/lodsQt0kDukvr3Q2K7CoGu/Planty?node-id=45-2)
- [Final UI — Figma](https://www.figma.com/design/lodsQt0kDukvr3Q2K7CoGu/Planty?node-id=46-2)
- [Prototype — Figma](https://www.figma.com/design/lodsQt0kDukvr3Q2K7CoGu/Planty?node-id=66-7)
- [Όλα τα Issues με αριθμητική σειρά](https://github.com/dimitris-123/Planty/issues?q=is%3Aissue+sort%3Acreated-asc)

## Παράδοση

Η τελική Γ΄ φάση περιλαμβάνει λειτουργικό Flutter demo σε Android, πραγματική ενημέρωση/διατήρηση δεδομένων, **release APK, ZIP πηγαίου κώδικα και README**. Το `AI_USE.md` συντάσσεται όπου απαιτείται για χρήση AI· οι αποκλίσεις από Figma καταγράφονται. Αυτές οι ενέργειες είναι χωρισμένες στα [#25](https://github.com/dimitris-123/Planty/issues/25), [#36](https://github.com/dimitris-123/Planty/issues/36), [#26](https://github.com/dimitris-123/Planty/issues/26), [#31](https://github.com/dimitris-123/Planty/issues/31) και [#32](https://github.com/dimitris-123/Planty/issues/32).
