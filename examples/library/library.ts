import type { ISql } from 'postgres';

export type Numeric = string;

export type Bigint = string;

export type Double = number;

export type Timestamptz = string;

export type Uuid = string;

export type Jsonb = string;

export type Json = string;

type Key<T, K extends keyof T> = { [P in K]: NonNullable<T[P]> };

export type Member = {
  name: string;
  borrowed: string[];
};

export const Member = (sql: ISql) => {
  const table = sql("member");
  const column = {
    name: sql("name"),
  };
  const all = sql`this.${column.name} as "name", array(select other.${sql("copy")} from ${sql("loan")} as other where other.${sql("member")} = this.${sql("name")} order by 1) as "borrowed"`;
  return {
    all: async (): Promise<Member[]> =>
      await sql<Member[]>`select ${all} from ${table} as this`,
    page: async (limit: number, after?: Key<Member, "name">): Promise<Member[]> =>
      await sql<Member[]>`select ${all} from ${table} as this ${after ? sql`where (this.${column.name}) > (${after.name})` : sql``} order by this.${column.name} limit ${limit}`,
    get: async (key: Key<Member, "name">): Promise<Member | undefined> =>
      (await sql<Member[]>`select ${all} from ${table} as this where this.${column.name} = ${key.name}`)[0],
    add: async (row: Pick<Member, "name">): Promise<Member> =>
      (await sql<Member[]>`insert into ${table} as this (${column.name}) values (${row.name}) returning ${all}`)[0]!,
    remove: async (key: Key<Member, "name">): Promise<Member | undefined> =>
      (await sql<Member[]>`delete from ${table} as this where this.${column.name} = ${key.name} returning ${all}`)[0],
  };
};

export type Title = {
  name: string;
};

export const Title = (sql: ISql) => {
  const table = sql("title");
  const column = {
    name: sql("name"),
  };
  const all = sql`this.${column.name} as "name"`;
  return {
    all: async (): Promise<Title[]> =>
      await sql<Title[]>`select ${all} from ${table} as this`,
    page: async (limit: number, after?: Key<Title, "name">): Promise<Title[]> =>
      await sql<Title[]>`select ${all} from ${table} as this ${after ? sql`where (this.${column.name}) > (${after.name})` : sql``} order by this.${column.name} limit ${limit}`,
    get: async (key: Key<Title, "name">): Promise<Title | undefined> =>
      (await sql<Title[]>`select ${all} from ${table} as this where this.${column.name} = ${key.name}`)[0],
    add: async (row: Pick<Title, "name">): Promise<Title> =>
      (await sql<Title[]>`insert into ${table} as this (${column.name}) values (${row.name}) returning ${all}`)[0]!,
    remove: async (key: Key<Title, "name">): Promise<Title | undefined> =>
      (await sql<Title[]>`delete from ${table} as this where this.${column.name} = ${key.name} returning ${all}`)[0],
  };
};

export type Copy = {
  name: string;
  title: string | null;
  onTheShelf: boolean;
  setAsideFor: string | null;
};

export const Copy = (sql: ISql) => {
  const table = sql("copy");
  const column = {
    name: sql("name"),
    title: sql("title"),
    onTheShelf: sql("on_the_shelf"),
    setAsideFor: sql("set_aside_for"),
  };
  const all = sql`this.${column.name} as "name", this.${column.title} as "title", this.${column.onTheShelf} as "onTheShelf", this.${column.setAsideFor} as "setAsideFor"`;
  return {
    all: async (): Promise<Copy[]> =>
      await sql<Copy[]>`select ${all} from ${table} as this`,
    page: async (limit: number, after?: Key<Copy, "name">): Promise<Copy[]> =>
      await sql<Copy[]>`select ${all} from ${table} as this ${after ? sql`where (this.${column.name}) > (${after.name})` : sql``} order by this.${column.name} limit ${limit}`,
    get: async (key: Key<Copy, "name">): Promise<Copy | undefined> =>
      (await sql<Copy[]>`select ${all} from ${table} as this where this.${column.name} = ${key.name}`)[0],
    byTitle: async (key: Key<Copy, "title">, limit?: number, after?: Key<Copy, "name">): Promise<Copy[]> =>
      await sql<Copy[]>`select ${all} from ${table} as this where this.${column.title} = ${key.title} ${after ? sql`and (this.${column.name}) > (${after.name})` : sql``} order by this.${column.name} limit ${limit ?? null}`,
    bySetAsideFor: async (key: Key<Copy, "setAsideFor">, limit?: number, after?: Key<Copy, "name">): Promise<Copy[]> =>
      await sql<Copy[]>`select ${all} from ${table} as this where this.${column.setAsideFor} = ${key.setAsideFor} ${after ? sql`and (this.${column.name}) > (${after.name})` : sql``} order by this.${column.name} limit ${limit ?? null}`,
    add: async (row: Pick<Copy, "name" | "title" | "onTheShelf" | "setAsideFor">): Promise<Copy> =>
      (await sql<Copy[]>`insert into ${table} as this (${column.name}, ${column.title}, ${column.onTheShelf}, ${column.setAsideFor}) values (${row.name}, ${row.title}, ${row.onTheShelf}, ${row.setAsideFor}) returning ${all}`)[0]!,
    change: async (row: Key<Copy, "name"> & Partial<Pick<Copy, "title" | "onTheShelf" | "setAsideFor">>): Promise<Copy | undefined> =>
      (await sql<Copy[]>`update ${table} as this set ${column.title} = ${row.title === undefined ? column.title : sql`${row.title}`}, ${column.onTheShelf} = ${row.onTheShelf === undefined ? column.onTheShelf : sql`${row.onTheShelf}`}, ${column.setAsideFor} = ${row.setAsideFor === undefined ? column.setAsideFor : sql`${row.setAsideFor}`} where this.${column.name} = ${row.name} returning ${all}`)[0],
    remove: async (key: Key<Copy, "name">): Promise<Copy | undefined> =>
      (await sql<Copy[]>`delete from ${table} as this where this.${column.name} = ${key.name} returning ${all}`)[0],
  };
};

export type Loan = {
  copy: string;
  member: string;
  title: string | null;
  heading: string | null;
};

export const Loan = (sql: ISql) => {
  const table = sql("loan");
  const column = {
    copy: sql("copy"),
    member: sql("member"),
  };
  const all = sql`this.${column.copy} as "copy", this.${column.member} as "member", (select other.${sql("title")} from ${sql("copy")} as other where other.${sql("name")} = this.${sql("copy")}) as "title", (select other.${sql("name")} from ${sql("title")} as other where other.${sql("name")} = (select other.${sql("title")} from ${sql("copy")} as other where other.${sql("name")} = this.${sql("copy")})) as "heading"`;
  return {
    all: async (): Promise<Loan[]> =>
      await sql<Loan[]>`select ${all} from ${table} as this`,
    page: async (limit: number, after?: Key<Loan, "copy">): Promise<Loan[]> =>
      await sql<Loan[]>`select ${all} from ${table} as this ${after ? sql`where (this.${column.copy}) > (${after.copy})` : sql``} order by this.${column.copy} limit ${limit}`,
    get: async (key: Key<Loan, "copy">): Promise<Loan | undefined> =>
      (await sql<Loan[]>`select ${all} from ${table} as this where this.${column.copy} = ${key.copy}`)[0],
    byMember: async (key: Key<Loan, "member">, limit?: number, after?: Key<Loan, "copy">): Promise<Loan[]> =>
      await sql<Loan[]>`select ${all} from ${table} as this where this.${column.member} = ${key.member} ${after ? sql`and (this.${column.copy}) > (${after.copy})` : sql``} order by this.${column.copy} limit ${limit ?? null}`,
    add: async (row: Pick<Loan, "copy" | "member">): Promise<Loan> =>
      (await sql<Loan[]>`insert into ${table} as this (${column.copy}, ${column.member}) values (${row.copy}, ${row.member}) returning ${all}`)[0]!,
    change: async (row: Key<Loan, "copy"> & Partial<Pick<Loan, "member">>): Promise<Loan | undefined> =>
      (await sql<Loan[]>`update ${table} as this set ${column.member} = ${row.member === undefined ? column.member : sql`${row.member}`} where this.${column.copy} = ${row.copy} returning ${all}`)[0],
    remove: async (key: Key<Loan, "copy">): Promise<Loan | undefined> =>
      (await sql<Loan[]>`delete from ${table} as this where this.${column.copy} = ${key.copy} returning ${all}`)[0],
  };
};

export type Hold = {
  member: string;
  title: string;
};

export const Hold = (sql: ISql) => {
  const table = sql("hold");
  const column = {
    member: sql("member"),
    title: sql("title"),
  };
  const all = sql`this.${column.member} as "member", this.${column.title} as "title"`;
  return {
    all: async (): Promise<Hold[]> =>
      await sql<Hold[]>`select ${all} from ${table} as this`,
    page: async (limit: number, after?: Key<Hold, "member" | "title">): Promise<Hold[]> =>
      await sql<Hold[]>`select ${all} from ${table} as this ${after ? sql`where (this.${column.member}, this.${column.title}) > (${after.member}, ${after.title})` : sql``} order by this.${column.member}, this.${column.title} limit ${limit}`,
    get: async (key: Key<Hold, "member" | "title">): Promise<Hold | undefined> =>
      (await sql<Hold[]>`select ${all} from ${table} as this where this.${column.member} = ${key.member} and this.${column.title} = ${key.title}`)[0],
    byMember: async (key: Key<Hold, "member">, limit?: number, after?: Key<Hold, "member" | "title">): Promise<Hold[]> =>
      await sql<Hold[]>`select ${all} from ${table} as this where this.${column.member} = ${key.member} ${after ? sql`and (this.${column.member}, this.${column.title}) > (${after.member}, ${after.title})` : sql``} order by this.${column.member}, this.${column.title} limit ${limit ?? null}`,
    byTitle: async (key: Key<Hold, "title">, limit?: number, after?: Key<Hold, "member" | "title">): Promise<Hold[]> =>
      await sql<Hold[]>`select ${all} from ${table} as this where this.${column.title} = ${key.title} ${after ? sql`and (this.${column.member}, this.${column.title}) > (${after.member}, ${after.title})` : sql``} order by this.${column.member}, this.${column.title} limit ${limit ?? null}`,
    add: async (row: Pick<Hold, "member" | "title">): Promise<Hold> =>
      (await sql<Hold[]>`insert into ${table} as this (${column.member}, ${column.title}) values (${row.member}, ${row.title}) returning ${all}`)[0]!,
    remove: async (key: Key<Hold, "member" | "title">): Promise<Hold | undefined> =>
      (await sql<Hold[]>`delete from ${table} as this where this.${column.member} = ${key.member} and this.${column.title} = ${key.title} returning ${all}`)[0],
  };
};

export type Reminder = {
  member: string;
  copy: string;
};

export const Reminder = (sql: ISql) => {
  const table = sql("reminder");
  const column = {
    member: sql("member"),
    copy: sql("copy"),
  };
  const all = sql`this.${column.member} as "member", this.${column.copy} as "copy"`;
  return {
    all: async (): Promise<Reminder[]> =>
      await sql<Reminder[]>`select ${all} from ${table} as this`,
    page: async (limit: number, after?: Key<Reminder, "member" | "copy">): Promise<Reminder[]> =>
      await sql<Reminder[]>`select ${all} from ${table} as this ${after ? sql`where (this.${column.member}, this.${column.copy}) > (${after.member}, ${after.copy})` : sql``} order by this.${column.member}, this.${column.copy} limit ${limit}`,
    get: async (key: Key<Reminder, "member" | "copy">): Promise<Reminder | undefined> =>
      (await sql<Reminder[]>`select ${all} from ${table} as this where this.${column.member} = ${key.member} and this.${column.copy} = ${key.copy}`)[0],
    byMember: async (key: Key<Reminder, "member">, limit?: number, after?: Key<Reminder, "member" | "copy">): Promise<Reminder[]> =>
      await sql<Reminder[]>`select ${all} from ${table} as this where this.${column.member} = ${key.member} ${after ? sql`and (this.${column.member}, this.${column.copy}) > (${after.member}, ${after.copy})` : sql``} order by this.${column.member}, this.${column.copy} limit ${limit ?? null}`,
    byCopy: async (key: Key<Reminder, "copy">, limit?: number, after?: Key<Reminder, "member" | "copy">): Promise<Reminder[]> =>
      await sql<Reminder[]>`select ${all} from ${table} as this where this.${column.copy} = ${key.copy} ${after ? sql`and (this.${column.member}, this.${column.copy}) > (${after.member}, ${after.copy})` : sql``} order by this.${column.member}, this.${column.copy} limit ${limit ?? null}`,
    add: async (row: Pick<Reminder, "member" | "copy">): Promise<Reminder> =>
      (await sql<Reminder[]>`insert into ${table} as this (${column.member}, ${column.copy}) values (${row.member}, ${row.copy}) returning ${all}`)[0]!,
    remove: async (key: Key<Reminder, "member" | "copy">): Promise<Reminder | undefined> =>
      (await sql<Reminder[]>`delete from ${table} as this where this.${column.member} = ${key.member} and this.${column.copy} = ${key.copy} returning ${all}`)[0],
  };
};
