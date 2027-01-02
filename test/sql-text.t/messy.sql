-- Two tables that point to each other, out of order and in capitals.
CREATE TABLE Shop ( No NUMERIC NOT NULL, best_shelf_id BigInt,PRIMARY KEY(no) ) ;
create
table shelf (id bigint not null generated always as identity, -- a number
  shop numeric not null, code text not null,
  UNIQUE ( shop , code ), unique (code), primary key (ID));
Alter Table shelf Add Foreign Key (Shop) References Shop(no); ALTER TABLE shop ADD FOREIGN KEY (best_shelf_id) REFERENCES SHELF(id);
