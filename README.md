## Záverečný projekt ELT procesu v PostgreSQL pomocou DBT 
### E-commerce orders & returns
#### 1. Úvod a popis zdrojových dát
#### 1.1 Výber datasetu

Na projekt sme vybrali praktický dataset `E-commerce orders & returns`, ktorý predstavuje online marketplace v indickom trhu. Vybrali sme si tento dataset na zaklade jeho rozsahu a taktiež kvôli tomu, že reprezentuje realne obchodne procesy.
<hr>

#### 1.2 Biznis procesy

Dataset zachytáva obchodné procesy **online marketplace**, ktoré súvisia s predajom produktov cez elektronický obchod. Uchováva informácie o **zákazníkoch, produktoch, objednávkach, jednotlivé položky objednávok a vrátenie tovaru**.
<hr>

#### 1.3 Typy údajov
Zdrojové dáta nájdete [tu](https://datastride.oranjestride.com/datasets). (je to Ecommerce orders & returns)

Dataset je tvorený z 5 CSV suborov, ktoré predstavujú oblasti fungovania online obchodu. Každý CSV súbor obsahuje špecifické údaje pre každú jednu entitu:

- `ecm_products` - eviduje informacie o kategorii, nazve produktu, cennikova cena, lokalita predaja a datum vydania
- `ecm_order_items` - eviduje informácie o cene, objednanom mnozstve a zlave jednotlivých položkiek objednávok
- `ecm_orders` - eviduje informacie o datumu, predajny kanal(web, app,...), sposob platby, kupony, stav dorucenia a datum dorucenia objednavky
- `ecm_returns` - eviduje informáce ako sú dovod, datum poziadania a navrat penazi na vratenie tovaru
- `ecm_customers` - eviduje informacie o mene, mail, mesto, stat, velkost mesta, datum vytvorenia uctu a predplatne expresnej sluzby zakaznika
<hr>

#### 1.4 ERD diagram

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

### 2 Dimenzionálny model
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

### 3. ELT proces pomocou DBT

#### 3.1 Extract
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

###3.2 Load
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
\COPY bronze.customers (customer_id, full_name, email, city, state, city_tier, signup_date, is_prime) FROM 'data/ecm_customers.csv' WITH (FORMAT CSV, HEADER TRUE, DELIMITER ',')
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


### Autori: Alex Meliška a Richard Bogdan


