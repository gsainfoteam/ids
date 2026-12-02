import { Children, type ReactNode } from 'react';

const PATH = /^([^\s<>]*\/)([^\s<>/]+)$/;

const isText = (child: ReactNode) => typeof child === 'string' || typeof child === 'number';

export function splitPath(title: ReactNode) {
  const children = Children.toArray(title);
  if (!children.every(isText)) return null;

  const path = PATH.exec(children.join(''));
  return path && { directory: path[1]!, file: path[2]! };
}
