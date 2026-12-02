import type { CodeBlockPromptProps } from '../parts/prompt';

export type CodeText = { text: string; prompt?: Omit<CodeBlockPromptProps, 'children'> };

export type CodePiece = CodeText & {
  kind: 'code' | 'command' | 'output';
  firstLine: number;
};

const SPACES_BETWEEN_PARTS = /^[ \t]*$/;

const withoutEdgeNewlines = (code: string) => code.replace(/^\n/, '').replace(/\n$/, '');

const lineCountOf = (text: string) => text.split('\n').length;

const isCommand = ({ prompt }: CodeText) => prompt !== undefined;

function kindOf(text: CodeText, isTranscript: boolean): CodePiece['kind'] {
  if (isCommand(text)) return 'command';
  return isTranscript ? 'output' : 'code';
}

export function piecesOf(texts: CodeText[]): CodePiece[] {
  const isTranscript = texts.some(isCommand);
  const written = isTranscript
    ? texts.filter((text) => isCommand(text) || !SPACES_BETWEEN_PARTS.test(text.text))
    : [{ text: texts.map(({ text }) => text).join('') }];

  let firstLine = 1;
  return written.map((piece) => {
    const text = withoutEdgeNewlines(piece.text.replace(/\r\n/g, '\n'));
    const placed = { ...piece, text, kind: kindOf(piece, isTranscript), firstLine };
    firstLine += lineCountOf(text);
    return placed;
  });
}

export const lineCountOfPieces = (pieces: CodePiece[]) =>
  pieces.reduce((count, { text }) => count + lineCountOf(text), 0);

export const copiedTextOf = (pieces: CodePiece[]) =>
  pieces
    .filter(({ kind }) => kind !== 'output')
    .map(({ text }) => text)
    .join('\n');
