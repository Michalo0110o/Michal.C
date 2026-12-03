-- 1.1. Średnia pensja wszystkich pracowników
SELECT ROUND(AVG(SALARY), 2) AS srednia_pensja
FROM EMPLOYEE;
 
-- 1.2. Średnia pensja i liczba pracowników na każdym stanowisku
SELECT JOB_POSITION_ID,
       ROUND(AVG(SALARY), 2) AS srednia_pensja,
       COUNT(*) AS liczba_pracownikow
FROM EMPLOYEE
GROUP BY JOB_POSITION_ID;
 
-- 1.3. Średni wiek pracowników w każdym departamencie
SELECT DEPARTMENT_ID,
       ROUND(AVG(TIMESTAMPDIFF(YEAR, BIRTH_DATE, CURDATE())), 2) AS sredni_wiek
FROM EMPLOYEE
WHERE DEPARTMENT_ID IS NOT NULL
GROUP BY DEPARTMENT_ID;
 
 
-- 2.1. Suma pensji w departamentach, od największej
SELECT DEPARTMENT_ID, SUM(SALARY) AS suma_pensji
FROM EMPLOYEE
WHERE DEPARTMENT_ID IS NOT NULL
GROUP BY DEPARTMENT_ID
ORDER BY suma_pensji DESC;
 
-- 2.2. Stanowiska z co najmniej 3 pracownikami i średnią pensją powyżej 3000
SELECT JOB_POSITION_ID, ROUND(AVG(SALARY), 2) AS srednia_pensja
FROM EMPLOYEE
GROUP BY JOB_POSITION_ID
HAVING COUNT(*) >= 3 AND AVG(SALARY) > 3000;
 
-- 2.3. Liczba różnych pensji w departamentach z więcej niż 4 pracownikami
SELECT DEPARTMENT_ID, COUNT(DISTINCT SALARY) AS liczba_roznych_pensji
FROM EMPLOYEE
WHERE DEPARTMENT_ID IS NOT NULL
GROUP BY DEPARTMENT_ID
HAVING COUNT(*) > 4
ORDER BY liczba_roznych_pensji ASC;
 
 
-- 3.1. Skopiowanie tabel do swojej bazy
CREATE TABLE DEPARTMENT AS
SELECT * FROM company_2025.DEPARTMENT;
 
CREATE TABLE JOB_POSITION AS
SELECT * FROM company_2025.JOB_POSITION;
 
-- 3.2. Liczba pracowników w każdym departamencie
SELECT d.DEPARTMENT_NAME, COUNT(e.DEPARTMENT_ID) AS liczba_pracownikow
FROM DEPARTMENT d
LEFT JOIN EMPLOYEE e ON e.DEPARTMENT_ID = d.DEPARTMENT_ID
GROUP BY d.DEPARTMENT_ID, d.DEPARTMENT_NAME;
 
-- 3.3. Imiona i nazwiska pracowników razem, w jednym wierszu na departament
SELECT d.DEPARTMENT_NAME,
       GROUP_CONCAT(
           CONCAT(e.FIRST_NAME, ' ', e.LAST_NAME)
           ORDER BY e.LAST_NAME, e.FIRST_NAME SEPARATOR ', '
       ) AS pracownicy
FROM DEPARTMENT d
LEFT JOIN EMPLOYEE e ON e.DEPARTMENT_ID = d.DEPARTMENT_ID
GROUP BY d.DEPARTMENT_ID, d.DEPARTMENT_NAME;
 
 
-- 4.1. Nazwiska i stanowiska pracowników urodzonych w latach 90.
SELECT LAST_NAME, JOB_POSITION_NAME
FROM EMPLOYEE
NATURAL JOIN JOB_POSITION
WHERE YEAR(BIRTH_DATE) BETWEEN 1990 AND 1999;
 
-- 4.2. Pięciu najmłodszych magazynierów
SELECT e.FIRST_NAME, e.LAST_NAME
FROM EMPLOYEE e
JOIN JOB_POSITION j ON j.JOB_POSITION_ID = e.JOB_POSITION_ID
WHERE j.JOB_POSITION_NAME = 'Magazynier'
ORDER BY e.BIRTH_DATE DESC, e.LAST_NAME, e.FIRST_NAME
LIMIT 5;
 
-- 4.3. Pary klientów, których identyfikatory różnią się o 5
SELECT a.SHORT_NAME AS klient_1, b.SHORT_NAME AS klient_2
FROM CLIENT a
JOIN CLIENT b ON b.CLIENT_ID = a.CLIENT_ID + 5;
 
 
-- 5.1. Średnia pensja na stanowiskach z więcej niż 3 pracownikami spoza IT i HR
SELECT j.JOB_POSITION_NAME, ROUND(AVG(e.SALARY), 2) AS srednia_pensja
FROM EMPLOYEE e
JOIN JOB_POSITION j ON j.JOB_POSITION_ID = e.JOB_POSITION_ID
JOIN DEPARTMENT d ON d.DEPARTMENT_ID = e.DEPARTMENT_ID
WHERE d.DEPARTMENT_NAME NOT IN ('IT', 'HR')
GROUP BY j.JOB_POSITION_ID, j.JOB_POSITION_NAME
HAVING COUNT(*) > 3;
 
-- 5.2. Najmłodsza i najstarsza osoba na każdym stanowisku, wraz z departamentem
SELECT j.JOB_POSITION_NAME, daty.osoba,
       e.FIRST_NAME, e.LAST_NAME, e.BIRTH_DATE, d.DEPARTMENT_NAME
FROM EMPLOYEE e
JOIN JOB_POSITION j ON j.JOB_POSITION_ID = e.JOB_POSITION_ID
LEFT JOIN DEPARTMENT d ON d.DEPARTMENT_ID = e.DEPARTMENT_ID
JOIN (
    SELECT JOB_POSITION_ID, MAX(BIRTH_DATE) AS data_urodzenia,
           'najmłodsza' AS osoba
    FROM EMPLOYEE
    GROUP BY JOB_POSITION_ID
 
    UNION ALL
 
    SELECT JOB_POSITION_ID, MIN(BIRTH_DATE) AS data_urodzenia,
           'najstarsza' AS osoba
    FROM EMPLOYEE
    GROUP BY JOB_POSITION_ID
) daty ON daty.JOB_POSITION_ID = e.JOB_POSITION_ID
      AND daty.data_urodzenia = e.BIRTH_DATE
ORDER BY j.JOB_POSITION_NAME, daty.osoba, e.LAST_NAME;