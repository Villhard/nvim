;; extends

; Имя аргумента в вызове: f(text=x). Отдельный захват, чтобы тема отличала его от параметров в def.
(keyword_argument
  name: (identifier) @variable.parameter.call)

; Имя класса в объявлении: class Foo(Base). Отдельный захват, чтобы тема выделяла объявление жирным, а упоминания типа - нет.
(class_definition
  name: (identifier) @type.definition)

; Имя __init__/__new__ в классе: объявление метода, а не вызов класса. nvim-treesitter помечает его @constructor, захват ниже идёт позже и побеждает, а вызов Foo() остаётся @constructor.
((class_definition
  body: (block
    (function_definition
      name: (identifier) @function.method)))
  (#any-of? @function.method "__new__" "__init__"))

; Спецификатор формата в f-string (:>4): часть интерполяции, как {}. Без захвата он зелёный, как строка.
(format_specifier) @punctuation.special
