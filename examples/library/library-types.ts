export type Day = string;

export type Member = {
  name: string;
};

export type Title = {
  name: string;
};

export type Copy = {
  name: string;
  title?: TitleKey;
  onTheShelf: boolean;
  setAsideFor?: MemberKey;
};

export type Loan = {
  copy: CopyKey;
  member: MemberKey;
};

export type Hold = {
  member: MemberKey;
  title: TitleKey;
};

export type Reminder = {
  member: MemberKey;
  copy: CopyKey;
};

export type MemberKey = Member["name"];
export type TitleKey = Title["name"];
export type CopyKey = Copy["name"];
export type LoanKey = Loan["copy"];
export type HoldKey = Pick<Hold, "member" | "title">;
export type ReminderKey = Pick<Reminder, "member" | "copy">;
