import type { ISql } from 'postgres';

export type Numeric = string;

export type Bigint = string;

type Key<T, K extends keyof T> = { [P in K]: NonNullable<T[P]> };

export type Member = {
  name: string;
};

export const Member = (sql: ISql) => {
  const table = sql("member");
  const column = {
    name: sql("name"),
  };
  const all = sql`${column.name} as "name"`;
  return {
    all: async (): Promise<Member[]> =>
      await sql<Member[]>`select ${all} from ${table}`,
    get: async (key: Key<Member, "name">): Promise<Member | undefined> =>
      (await sql<Member[]>`select ${all} from ${table} where ${column.name} = ${key.name}`)[0],
    add: async (row: Pick<Member, "name">): Promise<Member> =>
      (await sql<Member[]>`insert into ${table} (${column.name}) values (${row.name}) returning ${all}`)[0]!,
    remove: async (key: Key<Member, "name">): Promise<Member | undefined> =>
      (await sql<Member[]>`delete from ${table} where ${column.name} = ${key.name} returning ${all}`)[0],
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
  const all = sql`${column.name} as "name"`;
  return {
    all: async (): Promise<Title[]> =>
      await sql<Title[]>`select ${all} from ${table}`,
    get: async (key: Key<Title, "name">): Promise<Title | undefined> =>
      (await sql<Title[]>`select ${all} from ${table} where ${column.name} = ${key.name}`)[0],
    add: async (row: Pick<Title, "name">): Promise<Title> =>
      (await sql<Title[]>`insert into ${table} (${column.name}) values (${row.name}) returning ${all}`)[0]!,
    remove: async (key: Key<Title, "name">): Promise<Title | undefined> =>
      (await sql<Title[]>`delete from ${table} where ${column.name} = ${key.name} returning ${all}`)[0],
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
  const all = sql`${column.name} as "name", ${column.title} as "title", ${column.onTheShelf} as "onTheShelf", ${column.setAsideFor} as "setAsideFor"`;
  return {
    all: async (): Promise<Copy[]> =>
      await sql<Copy[]>`select ${all} from ${table}`,
    get: async (key: Key<Copy, "name">): Promise<Copy | undefined> =>
      (await sql<Copy[]>`select ${all} from ${table} where ${column.name} = ${key.name}`)[0],
    byTitle: async (key: Key<Copy, "title">): Promise<Copy[]> =>
      await sql<Copy[]>`select ${all} from ${table} where ${column.title} = ${key.title}`,
    bySetAsideFor: async (key: Key<Copy, "setAsideFor">): Promise<Copy[]> =>
      await sql<Copy[]>`select ${all} from ${table} where ${column.setAsideFor} = ${key.setAsideFor}`,
    add: async (row: Pick<Copy, "name" | "title" | "onTheShelf" | "setAsideFor">): Promise<Copy> =>
      (await sql<Copy[]>`insert into ${table} (${column.name}, ${column.title}, ${column.onTheShelf}, ${column.setAsideFor}) values (${row.name}, ${row.title}, ${row.onTheShelf}, ${row.setAsideFor}) returning ${all}`)[0]!,
    change: async (row: Copy): Promise<Copy | undefined> =>
      (await sql<Copy[]>`update ${table} set ${column.title} = ${row.title}, ${column.onTheShelf} = ${row.onTheShelf}, ${column.setAsideFor} = ${row.setAsideFor} where ${column.name} = ${row.name} returning ${all}`)[0],
    remove: async (key: Key<Copy, "name">): Promise<Copy | undefined> =>
      (await sql<Copy[]>`delete from ${table} where ${column.name} = ${key.name} returning ${all}`)[0],
  };
};

export type Loan = {
  copy: string;
  member: string;
};

export const Loan = (sql: ISql) => {
  const table = sql("loan");
  const column = {
    copy: sql("copy"),
    member: sql("member"),
  };
  const all = sql`${column.copy} as "copy", ${column.member} as "member"`;
  return {
    all: async (): Promise<Loan[]> =>
      await sql<Loan[]>`select ${all} from ${table}`,
    get: async (key: Key<Loan, "copy">): Promise<Loan | undefined> =>
      (await sql<Loan[]>`select ${all} from ${table} where ${column.copy} = ${key.copy}`)[0],
    byMember: async (key: Key<Loan, "member">): Promise<Loan[]> =>
      await sql<Loan[]>`select ${all} from ${table} where ${column.member} = ${key.member}`,
    add: async (row: Pick<Loan, "copy" | "member">): Promise<Loan> =>
      (await sql<Loan[]>`insert into ${table} (${column.copy}, ${column.member}) values (${row.copy}, ${row.member}) returning ${all}`)[0]!,
    change: async (row: Loan): Promise<Loan | undefined> =>
      (await sql<Loan[]>`update ${table} set ${column.member} = ${row.member} where ${column.copy} = ${row.copy} returning ${all}`)[0],
    remove: async (key: Key<Loan, "copy">): Promise<Loan | undefined> =>
      (await sql<Loan[]>`delete from ${table} where ${column.copy} = ${key.copy} returning ${all}`)[0],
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
  const all = sql`${column.member} as "member", ${column.title} as "title"`;
  return {
    all: async (): Promise<Hold[]> =>
      await sql<Hold[]>`select ${all} from ${table}`,
    get: async (key: Key<Hold, "member" | "title">): Promise<Hold | undefined> =>
      (await sql<Hold[]>`select ${all} from ${table} where ${column.member} = ${key.member} and ${column.title} = ${key.title}`)[0],
    byMember: async (key: Key<Hold, "member">): Promise<Hold[]> =>
      await sql<Hold[]>`select ${all} from ${table} where ${column.member} = ${key.member}`,
    byTitle: async (key: Key<Hold, "title">): Promise<Hold[]> =>
      await sql<Hold[]>`select ${all} from ${table} where ${column.title} = ${key.title}`,
    add: async (row: Pick<Hold, "member" | "title">): Promise<Hold> =>
      (await sql<Hold[]>`insert into ${table} (${column.member}, ${column.title}) values (${row.member}, ${row.title}) returning ${all}`)[0]!,
    remove: async (key: Key<Hold, "member" | "title">): Promise<Hold | undefined> =>
      (await sql<Hold[]>`delete from ${table} where ${column.member} = ${key.member} and ${column.title} = ${key.title} returning ${all}`)[0],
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
  const all = sql`${column.member} as "member", ${column.copy} as "copy"`;
  return {
    all: async (): Promise<Reminder[]> =>
      await sql<Reminder[]>`select ${all} from ${table}`,
    get: async (key: Key<Reminder, "member" | "copy">): Promise<Reminder | undefined> =>
      (await sql<Reminder[]>`select ${all} from ${table} where ${column.member} = ${key.member} and ${column.copy} = ${key.copy}`)[0],
    byMember: async (key: Key<Reminder, "member">): Promise<Reminder[]> =>
      await sql<Reminder[]>`select ${all} from ${table} where ${column.member} = ${key.member}`,
    byCopy: async (key: Key<Reminder, "copy">): Promise<Reminder[]> =>
      await sql<Reminder[]>`select ${all} from ${table} where ${column.copy} = ${key.copy}`,
    add: async (row: Pick<Reminder, "member" | "copy">): Promise<Reminder> =>
      (await sql<Reminder[]>`insert into ${table} (${column.member}, ${column.copy}) values (${row.member}, ${row.copy}) returning ${all}`)[0]!,
    remove: async (key: Key<Reminder, "member" | "copy">): Promise<Reminder | undefined> =>
      (await sql<Reminder[]>`delete from ${table} where ${column.member} = ${key.member} and ${column.copy} = ${key.copy} returning ${all}`)[0],
  };
};
