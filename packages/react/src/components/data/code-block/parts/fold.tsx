'use client';

import { useRef } from 'react';

import { ChevronDownIcon, ChevronUpIcon } from '@heroicons/react/20/solid';
import { flushSync } from 'react-dom';

import { useInternalTranslate } from '../../../../internal/translate';
import { IconButton } from '../../../action/icon-button';

type CodeBlockFoldProps = {
  className: string;
  controls: string;
  expanded: boolean;
  onExpandedChange: (expanded: boolean) => void;
};

export function CodeBlockFold({
  className,
  controls,
  expanded,
  onExpandedChange,
}: CodeBlockFoldProps) {
  const t = useInternalTranslate();
  const button = useRef<HTMLButtonElement>(null);
  const Chevron = expanded ? ChevronUpIcon : ChevronDownIcon;

  const keepButtonInViewAfterCollapse = () => {
    flushSync(() => onExpandedChange(false));
    button.current?.scrollIntoView({ block: 'nearest' });
  };

  return (
    <div className={className}>
      <IconButton
        ref={button}
        variant="transparent"
        size="tiny"
        aria-label={expanded ? t('common.collapse') : t('common.expand')}
        aria-expanded={expanded}
        aria-controls={controls}
        icon={<Chevron aria-hidden="true" className="size-5" />}
        onClick={expanded ? keepButtonInViewAfterCollapse : () => onExpandedChange(true)}
      />
    </div>
  );
}
