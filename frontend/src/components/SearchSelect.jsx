import { useEffect, useId, useState } from 'react';

function searchable(value) {
  return value.toLocaleLowerCase('ru').normalize('NFD').replace(/\p{Diacritic}/gu, '');
}

export function SearchSelect({ label, name, options, value, onChange, placeholder, disabled, required }) {
  const inputId = useId();
  const listId = inputId + '-list';
  const [query, setQuery] = useState(null);
  const [activeIndex, setActiveIndex] = useState(0);
  const expanded = query !== null && !disabled;
  const selected = options.find(option => option.value === value);
  const search = searchable(query?.trim() || '');
  const visible = expanded ? options.filter(option => searchable(option.label).includes(search)) : [];
  const activeOption = visible[activeIndex];

  useEffect(() => {
    if (expanded) document.getElementById(listId + '-' + activeIndex)?.scrollIntoView({ block: 'nearest' });
  }, [expanded, listId, activeIndex]);

  function open() {
    if (!expanded) {
      setQuery('');
      setActiveIndex(0);
    }
  }

  function choose(option) {
    onChange(option.value);
    setQuery(null);
  }

  function keyDown(event) {
    if (event.key === 'ArrowDown' || event.key === 'ArrowUp') {
      event.preventDefault();
      if (!expanded) open();
      else if (visible.length) {
        const step = event.key === 'ArrowDown' ? 1 : -1;
        setActiveIndex(index => Math.max(0, Math.min(visible.length - 1, index + step)));
      }
    } else if (expanded && event.key === 'Enter') {
      event.preventDefault();
      if (activeOption) choose(activeOption);
    } else if (expanded && event.key === 'Escape') {
      event.preventDefault();
      event.stopPropagation();
      setQuery(null);
    }
  }

  return (
    <div className="trip-edit-field trip-search-select" onBlur={event => {
      if (!event.currentTarget.contains(event.relatedTarget)) setQuery(null);
    }}>
      <label htmlFor={inputId}>{label}</label>
      <div className="trip-search-select-control">
        <input id={inputId} type="text" role="combobox" autoComplete="off" value={expanded ? query : selected?.label ?? ''}
          placeholder={placeholder} disabled={disabled} required={required && !value}
          aria-required={required} aria-autocomplete="list" aria-expanded={expanded}
          aria-controls={expanded ? listId : undefined} aria-activedescendant={activeOption ? listId + '-' + activeIndex : undefined}
          onFocus={open} onClick={open} onKeyDown={keyDown}
          onChange={event => { setQuery(event.target.value); setActiveIndex(0); }} />
        <input type="hidden" name={name} value={value} />
        {expanded && <div className="trip-search-select-popup">
          <ul id={listId} role="listbox" aria-label={label}>
            {visible.map((option, index) => (
              <li key={option.value} role="presentation">
                <button id={listId + '-' + index} type="button" role="option" aria-selected={value === option.value}
                  tabIndex={-1} className={index === activeIndex ? 'is-active' : ''}
                  onMouseDown={event => event.preventDefault()} onClick={() => choose(option)}>{option.label}</button>
              </li>
            ))}
          </ul>
          {!visible.length && <p className="trip-hint" role="status">Ничего не найдено</p>}
        </div>}
      </div>
    </div>
  );
}
