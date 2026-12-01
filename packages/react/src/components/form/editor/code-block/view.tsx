'use client';

import { NodeViewContent, NodeViewWrapper, type ReactNodeViewProps } from '@tiptap/react';

import { EditorCodeLanguage, languageOf } from './language';
import { CodeBlockContext } from '../../../data/code-block/context';
import { CodeBlockCopy } from '../../../data/code-block/parts/copy';
import { codeBlockStyle } from '../../../data/code-block/style';
import { ScrollArea } from '../../../layout/scroll-area';
import { editorStyle } from '../style';

const styles = codeBlockStyle({ variant: 'outline', captioned: true, labelled: false });
const { codeCaption, codePre } = editorStyle();

export function EditorCodeBlockView({ node, editor, updateAttributes }: ReactNodeViewProps) {
  return (
    <NodeViewWrapper as="figure" data-code-block="" className={styles.root()}>
      <CodeBlockContext value={{ code: node.textContent, styles }}>
        <figcaption
          dir="ltr"
          contentEditable={false}
          className={styles.caption({ className: codeCaption() })}
        >
          <EditorCodeLanguage
            language={languageOf(node.attrs.language)}
            disabled={!editor.isEditable}
            onLanguageChange={(language) => updateAttributes({ language })}
          />
        </figcaption>
        <div contentEditable={false}>
          <CodeBlockCopy />
        </div>
        <ScrollArea dir="ltr" orientation="horizontal" fade="x" className={styles.scroller()}>
          <ScrollArea.Viewport asChild>
            <pre
              dir="ltr"
              contentEditable="inherit"
              suppressContentEditableWarning
              className={styles.pre({ className: codePre() })}
            >
              <NodeViewContent<'code'> as="code" className={styles.code()} />
            </pre>
          </ScrollArea.Viewport>
        </ScrollArea>
      </CodeBlockContext>
    </NodeViewWrapper>
  );
}
