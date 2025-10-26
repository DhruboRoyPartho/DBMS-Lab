-- Discussion 2

-- Joining Tables(Inner Join)
SELECT au_lname, title_id FROM authors JOIN titleauthor ON authors.au_id=titleauthor.au_id


-- Task-1: Show the title of a boook, the corresponding author name
SELECT t.title AS BookTitle, a.au_fname+' '+a.au_lname AS AuthorName
FROM titles t
INNER JOIN titleauthor ta ON t.title_id = ta.title_id
INNER JOIN authors a ON ta.au_id = a.au_id;


-- Task-2: Show the title of a book, the corresponding author and publisher name
SELECT t.title, a.au_fname, p.pub_name
FROM titles t
INNER JOIN titleauthor ta ON t.title_id = ta.title_id
INNER JOIN authors a ON a.au_id = ta.au_id
INNER JOIN publishers p ON t.pub_id = p.pub_id;

-- test
select * from sys.tables
select * from titleauthor
select * from titles
select * from publishers
select * from authors