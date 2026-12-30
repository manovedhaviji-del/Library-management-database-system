-- Library Management System

-- Remove old tables
DROP TABLE IF EXISTS Transactions;
DROP TABLE IF EXISTS Users;
DROP TABLE IF EXISTS Books;

-- Create Books Table
CREATE TABLE Books (
    book_id INT PRIMARY KEY,
    book_name VARCHAR(100),
    author VARCHAR(100),
    available_copies INT
);

-- Create Users Table
CREATE TABLE Users (
    user_id INT PRIMARY KEY,
    user_name VARCHAR(100),
    email VARCHAR(100)
);

-- Create Transactions Table
CREATE TABLE Transactions (
    transaction_id INT PRIMARY KEY,
    book_id INT,
    user_id INT,
    issue_date DATE,
    return_date DATE,
    status VARCHAR(20),
    FOREIGN KEY (book_id) REFERENCES Books(book_id),
    FOREIGN KEY (user_id) REFERENCES Users(user_id)
);

-- Insert Books
INSERT INTO Books VALUES
(101, 'Java Programming', 'James Gosling', 5),
(102, 'Python Basics', 'Guido Rossum', 3),
(103, 'SQL Guide', 'John Smith', 4);

-- Insert Users
INSERT INTO Users VALUES
(1, 'Viji', 'viji@gmail.com'),
(2, 'Priya', 'priya@gmail.com'),
(3, 'Arun', 'arun@gmail.com');

-- View Books
SELECT * FROM Books;

-- View Users
SELECT * FROM Users;

-- Issue a Book
START TRANSACTION;

UPDATE Books
SET available_copies = available_copies - 1
WHERE book_id = 101
AND available_copies > 0
AND EXISTS (
    SELECT 1 FROM Users WHERE user_id = 1
);

SET @issued = ROW_COUNT();

INSERT INTO Transactions
(transaction_id, book_id, user_id, issue_date, return_date, status)
SELECT 1, 101, 1, '2026-12-29', NULL, 'Issued'
WHERE @issued = 1;

COMMIT;

-- View Issued Books
SELECT
    T.transaction_id,
    U.user_name,
    B.book_name,
    T.issue_date,
    T.status
FROM Transactions T
JOIN Users U ON T.user_id = U.user_id
JOIN Books B ON T.book_id = B.book_id
WHERE T.status = 'Issued';

-- Return a Book
START TRANSACTION;

UPDATE Transactions
SET return_date = '2026-12-30',
    status = 'Returned'
WHERE transaction_id = 1
AND status = 'Issued';

SET @returned = ROW_COUNT();

UPDATE Books
SET available_copies = available_copies + 1
WHERE book_id = 101
AND @returned = 1;

COMMIT;

-- View Returned Books
SELECT * FROM Transactions
WHERE status = 'Returned';

-- Final Book Availability
SELECT * FROM Books;
