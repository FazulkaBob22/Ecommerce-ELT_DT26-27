## Záverečný projekt ELT procesu v PostgreSQL pomocou DBT: E-commerce orders & returns
## 1. Úvod a popis zdrojových dát
### 1.1 Výber datasetu

Na projekt sme vybrali praktický dataset `E-commerce orders & returns`, ktorý predstavuje online marketplace v indickom trhu. Vybrali sme si tento dataset na zaklade jeho rozsahu a taktiež kvôli tomu, že reprezentuje realne obchodne procesy.
<hr>

### 1.2 Biznis procesy

Dataset zachytáva obchodné procesy **online marketplace**, ktoré súvisia s predajom produktov cez elektronický obchod. Uchováva informácie o **zákazníkoch, produktoch, objednávkach, jednotlivé položky objednávok a vrátenie tovaru**.
<hr>

### 1.3 Typy údajov
Zdrojové dáta nájdete [tu](https://datastride.oranjestride.com/datasets). (je to Ecommerce orders & returns)

Dataset je tvorený z 5 CSV suborov, ktoré predstavujú oblasti fungovania online obchodu. Každý CSV súbor obsahuje špecifické údaje pre každú jednu entitu:

- `ecm_products` - eviduje informacie o kategorii, nazve produktu, cennikova cena, lokalita predaja a datum vydania
- `ecm_order_items` - eviduje informácie o cene, objednanom mnozstve a zlave jednotlivých položkiek objednávok
- `ecm_orders` - eviduje informacie o datumu, predajny kanal(web, app,...), sposob platby, kupony, stav dorucenia a datum dorucenia objednavky
- `ecm_returns` - eviduje informáce ako sú dovod, datum poziadania a navrat penazi na vratenie tovaru
- `ecm_customers` - eviduje informacie o mene, mail, mesto, stat, velkost mesta, datum vytvorenia uctu a predplatne expresnej sluzby zakaznika
<hr>

### 1.4 ERD diagram

<p align="center">
  <img src="https://github.com/FazulkaBob22/Ecommerce-ELT_DT26-27/blob/main/ecommerce_erd.png?raw=true" alt="Ecommerce ERD">
</p>

> <p align=center>Obrázok 1. ERD schéma Ecommerce</p>
<hr>

#### 1.5 Zameranie analýzy
Analýza daného datasetu bola zameraná na **objednávky, vrátenia, zákazníkov a mestá**. Zameriavali sme sa na údaje ktoré by mohli zaujímať biznis, napr:

- najviac vrátené kategorie produktov
- mestá s najväčším množstvom objednávok
- najdrahšie objednávky podla mesta
- zakazníci minuli najviac peňazí 
- počet objednávok v čase po mesiacoch
<hr>

## 2 Dimenzionálny model
Vybrali sme si pre náš projekt star schema, ktorá obsahuje jednu tabuľku faktov a päť tabuliek dimenzií:

- `fact_order_item`: obsahuje údaje o jednej položke v jednej objednávke. Sú tu údaje o množstve, cene za kus, percentuálnej zľave, počet vrátení a cena reklamácie.
- `dim_customer`: údaje o zákaznikoch (meno, mail, mesto, štát, veľkosť mesta, dátum vytvorenia účtu a predplatné). `Typ SCD 1`.
- `dim_order`: údaje o objednávke (predajný kanál, spôsob platby, kupónový kód, stav doručenia a dátum doručenia). `Typ SCD 1`.
- `dim_product`: údaje o produkte (kategória, názov produktu, cenníkova cena, lokalita predaja a dátum vydania) `Typ SCD 1`.
- `dim_return_reason`: obsahuje dôvod vrátenia. `SCD 1`.
- `dim_date`: údaje o dátume (celý dátum, deň, mesiac, rok, deň v týždni, názov dňa, týždeň, názov dňa a štvrť rok). `SCD 0`.
<br>

Diagram nižšie znázorňuje prepojenie tabuľky faktov a dimenzii. V projekte používame architektúru `Bronze` → `Silver` → `Gold` → `Reporting`.

<p align="center">
  <img src="https://github.com/FazulkaBob22/Ecommerce-ELT_DT26-27/blob/main/ecommerce_star_schema.png" alt="Ecommerce ERD">
</p>

> <p align=center>Obrázok 2. Schéma hviezdy pre Ecommerce</p>
<hr>

## 3. ELT proces pomocou DBT

### 3.1 Extract
#### 3.1.1 Bronze vrstva
Dáta sme extrahovali z datasetu pozostávajúceho z piatich `CSV` súborov, ktoré sme umiestnili do priečinka `ingestion`.V tomto priečinku sa nachádza aj SQL skript `ingestion.sql`, ktorý slúži na vytvorenie **schémy, tabuliek a importovanie dát** na vytvorenie našej prvej vrstvy `bronze`. Bronze vrstva nám slúži na **načítanie údajov**, ktoré sme rovno **pretypovali** na správne **dátové typy**.

`CREATE SCHEMA IF NOT EXISTS bronze;`
> vytvorenie schémy

```
CREATE TABLE IF NOT EXISTS bronze.customers (
    customer_id INT,
    full_name VARCHAR(50),
    email VARCHAR(50),
    city VARCHAR(40),
    state VARCHAR(40), 
    city_tier INT,     
    signup_date DATE,
    is_prime SMALLINT,
    _source_file TEXT DEFAULT 'ecm_customers.csv',
    _loaded_at TIMESTAMPTZ DEFAULT now()
);
```
<hr>

### 3.2 Load
#### 3.2.1 Naplnenie bronze vrstvy
Následne, sme začali transakciu pomocou príkazu `BEGIN` kde sme vykonávali
operácie na **prípravu a naplnenie tabuliek**.

```
TRUNCATE bronze.customers,
bronze.order_items,
bronze.orders,
bronze.products,
bronze.returns;
```
> vyčistenie dát z tabuliek

```
\COPY bronze.customers (customer_id, full_name, email, city, state, city_tier, signup_date, is_prime) 
FROM 'data/ecm_customers.csv' WITH (FORMAT CSV, HEADER TRUE, DELIMITER ',')
```
> Ukážka načítania dát z tabuľky

Na načítanie dát sme využili príkaz `\COPY`,  pomocou ktorého importujeme údaje zo
zdrojového `CSV` súboru do tabuľky `bronze.customers`.Súčasťou príkazu je aj cesta k zdrojovému súboru, z ktorého sa údaje načítavajú. Pri importe sme definovali aj parametre vstupného súboru:

- `FORMAT CSV` - formát zdrojového súboru
- `HEADER TRUE` - prvý riadok súboru obsahuje názvy stĺpcov
- `DELIMETER ','` - oddeľovací znak medzi hodnotami

Po úspešnom vykonaní operácií použijeme príkaz `COMMIT`, ktorým potvrdíme vykonané zmeny v databáze a ukončíme transakciu.

Teraz, máme `bronze` vrstvu hotovú a môžeme spustiť SQL skript pomocou `PostreSQL` klienta ***psql***,
ktorý vykoná všetky príkazy potrebné na vytvorenie a naplnenie `bronze` vrstvy.

```
psql -h localhost -U postgres -d ecommerce_dbt -f ingestion.sql
```
<hr>

#### 3.2.2 Zdroje (sources.yml)

Aby DBT vedeli pracovať s údajmi z `bronze` vrstvy, tak vytvoríme konfiguračný súbor `sources.yml`:

```
version: 1

sources:
  - name: bronze
    schema: bronze
    tables:
      - name: customers
      - name: order_items
      - name: orders
      - name: products
      - name: returns
```
Slúži na definovanie zdrojových tabuliek, s ktorými bude DBT pracovať:
- `version` - verzia
- `sources` - označuje začiatok definície zdrojových tabuliek
- `name: bronze` - názov zdroja
- `schema` - názov PostgreSQL schémy
- `tables` - zoznam tabuliek patriacich zdroju
- `name: customers` - názov tabuľky v PostgreSQL
<hr>

### 3.3 Transform

Po extrahovaní a načítaní zdrojových údajov do `bronze` vrstvy môžeme pokračovať ***transformáciou***.
V rámci transformácie sme vytvorili `silver` vrstvu zobrazený v databáze ako `view` na **čistenie, štandardizáciu a validáciu dát**, a aj `gold` vrstvu zobrazená ako table na 
**vytvorenie analytického modelu na reporting a analýzy.**
<hr>

#### 3.3.1 Silver vrstva

```
SELECT
    customer_id,
    NULLIF(TRIM(full_name),'') AS full_name,
    NULLIF(TRIM(email),'') AS email,
    NULLIF(TRIM(city),'') AS city,
    NULLIF(TRIM(state),'') AS state,
    city_tier,  
    signup_date,
    is_prime
FROM {{source('bronze','customers')}}
```
> ukážka silver vrstvy stg_customers


 
Dátové typy sme správne nastavili už pri `bronze` vrstve, v `silver` vrstve nebolo potrebné vykonávať dodatočné pretypovanie údajov, `silver` vrstva bola zameraná na čistenie textových atribútov pomocou `TRIM()` ktorá odstráni medzery pred a na konci textového reťazca a `NULLIF()` ktorý mení prázdne reťazce na `NULL`. V modeli `stg_orders` sme pomocou `COALESCE()` nahradili chýbajúci kupón hodnotou none.
DBT funkcia `source()` vyhľadá definíciu zdroja v `sources.yml` podla názvu **schémy a tabuľky**.
<hr>

#### 3.3.2 Testy silver vrstvy
```
- name: stg_customers
    columns:
      - name: customer_id
        data_tests:
          - unique
          - not_null
      - name: is_prime
        data_tests:
          - accepted_values:
              arguments:
                values: [0,1]
      - name: city_tier
        data_tests:
        - accepted_values:
              arguments:
                values: [1,2,3]  
```
> ukážka časti yml testu na silver vrstvu

Testy v `silver` vrstve sa zaoberajú kontrolou **jedinečnosti primárnych kľúčov** pomocou `unique`, **existencie primárnych kľúčov** pomocou `not_null` a **akceptovaných hodnôt** pre atribúty `is_prime`
a `city_tier`, syntax sa skladá z:
- `name: stg_customers` - názov modelu, ktorý testujeme
- `columns` - zoznam atribútov modelu, ktoré testujeme
- `name: customer_id` - názov atributu
- `data_tests` - testy ktoré sa máju vyskákate pre daný atribút
- `unique` - unikátnost
- `not_null` - nenulová hodnota
- `accepted_values` - pole hodnôt ktoré sú povolene pre daný atribút
<hr>

#### 3.3.3 Gold vrstva

Po úprave údajov v `silver` vrstve pokračujeme vytvorením `gold` vrstvy. Slúži na vytvorenie **finálneho analytického modelu** `star schémy`. V tejto vrstve vytvárame tabuľku **faktov** a **dimenzií**, ktoré medzi sebou prepájame a využívame na **reporting a analytické spracovanie údajov**.
<hr>

#### 3.3.4 Tabuľka faktov fact_order_item
```
{{
    config(
        indexes=[
            {'columns':['order_id']},
            {'columns':['product_id']},
            {'columns':['date_id']},
            {'columns':['customer_id']},
            {'columns':['return_reason_id']},
        ]
    )
}}
WITH r AS (
    SELECT
        item_id,
        reason,
        COUNT(*) OVER (PARTITION BY item_id) AS return_count,
        SUM(refund_amount) OVER (PARTITION BY item_id) AS return_total,
        ROW_NUMBER() OVER (PARTITION BY item_id ORDER BY requested_date DESC, return_id DESC) AS rn
    FROM {{ ref('stg_returns') }}
)
SELECT
    oi.item_id,
    oi.order_id,
    oi.product_id,
    dd.date_id,
    o.customer_id,
    drr.return_reason_id,
    oi.quantity,
    oi.unit_price,
    oi.discount_pct,
    COALESCE(r.return_count, 0)::INT AS return_count,
    COALESCE(r.return_total, 0)::DECIMAL(10,2) AS refund_total
FROM {{ref('stg_order_items')}} oi
JOIN {{ref('stg_orders')}} o ON o.order_id = oi.order_id
JOIN {{ref('dim_date')}} dd ON dd.order_date = o.order_date
LEFT JOIN r ON r.item_id = oi.item_id AND r.rn = 1
LEFT JOIN {{ ref('dim_return_reason') }} drr ON drr.reason = r.reason
```
> tabulka faktov


Tabuľka `fact_order_item` je tabuľka `faktov`, v ktorej **jeden riadok predstavuje jednu položku objednávky**. Primárnym kľúčom je `item_id` a cudzie kľúče ju prepájajú s dimenziami. Pomocou `config()` sme na cudzích kľúčoch vytvorili `indexy`, ktoré **slúžia na rýchlejšie prepájanie tabuliek**.

V časti `WITH r AS` sme pripravili údaje o vrátení pomocou **window funkcií**, pretože jedna položka môže mať viac vrátení:

- `COUNT(*) OVER (PARTITION BY item_id)`- spočíta počet vrátení pre položku
- `SUM(refund_amount) OVER (PARTITION BY item_id)` - spočíta celkovú vrátenú sumu pre položku
- `ROW_NUMBER() OVER (PARTITION BY item_id ORDER BY requested_date DESC, return_id DESC)` - očísluje vrátenia od najnovšej

Podmienkou `r.rn = 1 `vyberieme iba najnovšie vrátenie, aby sa riadky v tabuľke faktov neduplikovali. `JOIN` používame na pripojenie **objednávok a dátumu**, 
`LEFT JOIN` na **vrátenia**, aby v tabuľke ostali aj položky, ktoré neboli vrátené. `COALESCE()` mení hodnoty `NULL` na 0 v metrikách `return_count` a `refund_total`. 
Cez DBT funkciu `ref()` sa odkazujeme na iné modely, vďaka čomu DBT vie, v akom poradí ich má vytvoriť.
<hr>

#### 3.3.5 Dimenzia dim_date
```
WITH d AS (
     SELECT DISTINCT order_date
     FROM {{ref('stg_orders')}}
)
SELECT
     TO_CHAR(order_date, 'YYYYMMDD')::INT AS date_id,
     order_date,
     EXTRACT(DAY FROM order_date)::INT AS day,
     EXTRACT(MONTH FROM order_date)::INT AS month,
     EXTRACT(YEAR FROM order_date)::INT AS year,
     EXTRACT(ISODOW FROM order_date)::INT AS day_of_week,
     TO_CHAR(order_date,'Day')::VARCHAR(20) AS day_name,
     EXTRACT(WEEK FROM order_date)::INT AS week,
     TO_CHAR(order_date,'Month')::VARCHAR(20) AS month_name,
     EXTRACT(QUARTER FROM order_date)::INT AS quarter
FROM d
```
> tabuľka dimenzii pre dátum

Tabuľka `dim_date` je **dimenzia dátumu**. V časti `WITH d AS` vyberieme pomocou `DISTINCT` iba jedinečné dátumy objednávok z modelu `stg_orders`, z ktorých potom vytvoríme atribúty:

- `date_id` - kľúč dimenzie vo formáte YYYYMMDD, vytvorený pomocou TO_CHAR() a pretypovaný na INT
- `order_date` - dátum objednávky
- `day, month, year` - deň, mesiac a rok získané pomocou EXTRACT()
- `day_of_week` - poradie dňa v týždni podľa ISO (1 = pondelok)
- `day_name, month_name` - názov dňa a mesiaca
- `week, quarter` - číslo týždňa a štvrťroka

Dimenzia slúži na **analýzu údajov v čase**, napríklad počet objednávok podľa mesiacov.
<hr>

#### 3.3.6 Testy gold vrstvy
```
models:
  - name: dim_customer
    columns:
      - name: customer_id
        data_tests:
          - unique
          - not_null
      - name: full_name
        data_tests:
          - not_null
      - name: email
        data_tests:
          - not_null
      - name: city
        data_tests:
          - not_null
```
> ukážka časti yml testu na gold vrstvu

Funguje podobne ako sme mali v `silver` vrstve, ale navyše kontrolujeme pomocou `not_null` aj daľšie atribúty okrem `return_reason_id` a `delivered_date`, ktoré môžu byť prázdne. V tabuľke faktou používame aj test `relationships`, ktorý kontroluje, či hodnoty cudzích klúčov existujú v príslušných dimenziách.
<hr>

#### 3.3.7 Vlastné testy

Okrem testov v `yml` súboroch sme v priečinku `tests` vytvorili aj vlastné testy pomocou **SQL dotazov**.
```
SELECT * FROM {{ref('dim_customer')}}
WHERE email NOT LIKE '%@%.%'
```
> ukážka vlastného testu testing_customers_email_mrt.sql

Test kontroluje, či majú e-maily zákazníkov v dimenzii `dim_customer` správny tvar:

- `SELECT * FROM` - vyberie všetky atribúty
- `{{ref('dim_customer')}}` - odkaz na model, ktorý testujeme
- `WHERE email NOT LIKE '%@%.%'` - vyberie iba e-maily, ktoré neobsahujú znak @ a za ním bodku
- `%` - nahrádza ľubovoľný počet znakov

Vlastné testy v DBT **fungujú tak, že hľadá nesprávne záznamy**. Ak dotaz nevráti žiadny riadok, test prejde, ak vráti aspoň jeden riadok, test zlyhá. Hodnoty NULL tento test nezachytí, tie pri atribúte email kontroluje test `not_null` v `mrt_schema.yml`.
<hr>

#### 3.3.8 SCD typy dimenzií

`Dim_date` je `typ 0`, údaje o dátume sa nemenia, `dim_customer`, `dim_product`, `dim_order` a `dim_return_reason` sú `Typ 1`, pri každom dbt run sa tabuľky vytvoria nanovo a história sa neuchová
<hr>


### Autori: Alex Meliška a Richard Bogdan
<hr>

## 4. Analytické reporty a vizualizácia dát v pgAdmin

Pripravili sme **päť** dbt `reporting` modelov (nachádzajú sa v `models/reporting`), keď spustíme `dbt build` tak vzniknú ako pohľady. Dotazy ktoré sme používali v `Query Builder` v `PgAdmin` sú uložené v `analysis/analytic_queries.sql`, dotazy sme následne zobrazili pomocou `Graph Visualiser` a uložili ako `PNG` obrázky do priečinku `analysis/`.
<hr>

### 4.1 Graf 1: Najviac vrátené kategórie produktov

Táto vizualizácia zobrazuje **kategórie podľa množstva vráteného tovaru**. Graf nám ukazuje, že najčastejšie vrátenou kategóriou je `Fashion`, zatiaľ čo všetky ostatné sú oveľa menej často vratené. Čo dáva zmysel, kedže je to online obchod a zákaznici si nemôžu odmerať oblečenie.
```
SELECT category, return_count
FROM dbt_reporting.rpt_categories_by_return_count
```
<p align="center">
  <img src="https://github.com/FazulkaBob22/Ecommerce-ELT_DT26-27/blob/main/analyses/graph_categories_by_return_count.png?raw=true" alt="category by return">
</p>

> <p align=center>Graf 1 Kategorie s najväčším počtom vrátení</p>
<hr>

### 4.2 Graf 2: Mesta s najväčším počtom kúpených produktov

Táto vizualizácia nám zobrazuje 10 miest, podľa **počtu kúpených produktov**. Najväčši podiel koláča majú `Mumbai` a `Delhi`. Skoro všetky mestá na grafe sú na liste desiatich najväčších miest Indie, okrem Nagpur (je trináste najväčšie mesto).

```
SELECT city, items_bought
FROM dbt_reporting.rpt_cities_by_amount_of_items_bought
LIMIT 10
```
<p align="center">
  <img src="https://github.com/FazulkaBob22/Ecommerce-ELT_DT26-27/blob/main/analyses/graph_cities_by_amount_of_items_bought.png?raw=true" alt="cities by amount bought">
</p>

> <p align=center>Graf 2 Mestá s najväčším počtom kúpených produktov</p>
<hr>

### 4.3 Graf 3: Najdrahšie Objednávky podľa mesta

Táto vizualizácia nám ukazuje **peňažnú hodnotu siedmich najdrahších objednávok a mesto ku ktorému patria**. Najdrahšia objednávka je v `Jammu` (70 tisíc) a tesne za ňou je `Delhi` (67 tisíc) a `Bengaluru` (63 tisíc). Všetky ostatné objednávky boli pod 60 tisíc. 
```
SELECT city, whole_order
FROM dbt_reporting.rpt_city_most_expensive_orders
```
<p align="center">
  <img src="https://github.com/FazulkaBob22/Ecommerce-ELT_DT26-27/blob/main/analyses/graph_city_most_expensive_orders.png?raw=true" alt="city most expensive orders">
</p>

> <p align=center>Graf 3 Najdrahšie objednávky podľa mesta</p>
<hr>

### 4.4 Graf 4: Zákaznici ktorý minuli najviac peňazí

Táto vizualizácia nám zobrazuje **siedmich zákaznikov ktorí minuli najviac peňazí a ich mená**. Zakazník, ktorý bezkonkurenčne minul najviac peňazí je `Mary Das` (869 tisíc), všetci ostatní zákazníci minuli 300 tisíc a menej.
```
SELECT name, amount_spent
FROM dbt_reporting.rpt_customers_by_amount_spent
```
<p align="center">
  <img src="https://github.com/FazulkaBob22/Ecommerce-ELT_DT26-27/blob/main/analyses/graph_customers_by_amount_spent.png?raw=true" alt="customers by amount spent">
</p>

> <p align=center>Graf 4 Zákaznici ktorí minuli najviac peňazí</p>
<hr>

### 4.5 Graf 5: Vývoj objednávok podľa mesiacov

Na tejto vizualizácíi vidíme **vývoj počtu objednávok v čase podľa mesiacov**. Vidíme že najviac objednávok sa uskutočnilo v `októbri 2025` a `októbri 2024`.
```
SELECT order_month, order_amount
FROM dbt_reporting.rpt_orders_by_month
ORDER BY order_month ASC
```
<p align="center">
  <img src="https://github.com/FazulkaBob22/Ecommerce-ELT_DT26-27/blob/main/analyses/graph_orders_by_month.png?raw=true" alt="orders by month">
</p>

> <p align=center>Graf 5 Vývoj objednávok podľa mesiacov</p>
<hr>

### 4.6 Graf závislosti

Ukazuje nám, ktorý model vychádza z ktorého a ako dáta tečú od zdrojov po výsledné tabuľky. DBT ho zostaví automaticky podľa funkcií `source()` a `ref()`.
Na zobrazenie grafu potrebujeme použiť DBT príkazy `dbt docs generate` a `dbt docs serve`

- `dbt docs generate`: vytvorí dokumentáciu projektu
- `dbt docs serve`: zapne lokálny server na zobrazenie dokumentácie

<p align="center">
  <img src="https://github.com/FazulkaBob22/Ecommerce-ELT_DT26-27/blob/main/lineage_graph.png?raw=true" alt="linear graph">
</p>
<hr>

### Vyhlásenie o použití AI pri tvorbe projektu
AI bolo použité pri týchto aspektoch projektu:
- Pri písaní window functions
- Vysvetlenie chybných sql prikazov
- Pomoc pri dokumentácii faktovej tabuľky
<hr>

## Autori: Alexander Meliška a Richard Bogdan
