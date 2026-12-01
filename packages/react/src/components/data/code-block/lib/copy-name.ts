export const nameHoldingItsText = (text: string, name: string) =>
  ` ${name} `.includes(` ${text} `) ? name : `${text} ${name}`;
