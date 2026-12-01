import { languageKey, type CodeBlockToken, type CodeLine, type CodeSegment } from './highlight';

export type CodeBlockChange = Extract<CodeBlockToken, 'inserted' | 'deleted'>;
export type CodeRow = { change?: CodeBlockChange; sign?: CodeSegment; segments: CodeLine };

const CONTEXT_SIGN = ' ';

const isDiff = (language: string) => languageKey(language) === 'diff';

const changeOf = ([first]: CodeLine): CodeBlockChange | undefined =>
  first?.token === 'inserted' || first?.token === 'deleted' ? first.token : undefined;

const startsWithASign = (line: CodeLine) =>
  changeOf(line) !== undefined || line[0]?.text.startsWith(CONTEXT_SIGN) === true;

const hasCodeAfterItsSign = ([first]: CodeLine) => first!.text.trimEnd().length > 1;

const leavesASpaceAfterItsSign = ([first]: CodeLine) => first!.text[1] === ' ';

function signLengthOf(lines: CodeLine[]) {
  const signed = lines.filter((line) => startsWithASign(line) && hasCodeAfterItsSign(line));
  return signed.every(leavesASpaceAfterItsSign) ? 2 : 1;
}

function rowOf(line: CodeLine, signLength: number): CodeRow {
  if (!startsWithASign(line)) return { sign: { text: '' }, segments: line };

  const [first, ...rest] = line;
  const { text, token } = first!;
  const code = text.slice(signLength);
  return {
    change: changeOf(line),
    sign: { text: text.slice(0, signLength), token },
    segments: code === '' ? rest : [{ text: code, token }, ...rest],
  };
}

export function rowsOf(lines: CodeLine[], language: string): CodeRow[] {
  if (!isDiff(language)) return lines.map((segments) => ({ segments }));
  const signLength = signLengthOf(lines);
  return lines.map((line) => rowOf(line, signLength));
}
