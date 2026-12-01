'use client';

import { type ComponentProps } from 'react';

export type CodeBlockPromptProps = ComponentProps<'kbd'> & {
  symbol?: string;
};

export function CodeBlockPrompt(_: CodeBlockPromptProps) {
  return null;
}

CodeBlockPrompt.displayName = 'CodeBlock.Prompt';
