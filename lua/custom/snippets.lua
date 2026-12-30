local ls = require 'luasnip'
local snippet = ls.parser.parse_snippet
ls.add_snippets('python', {
  snippet('main', 'if __name__ == "__main__":\n\t${0:main()}'),
  snippet('dc', '@dataclass\nclass ${1:Record}:\n\t${2:name}: ${0:str}'),
  snippet('test', 'def test_${1:case}():\n\tassert ${0:True}'),
  snippet('fixture', '@pytest.fixture\ndef ${1:sample}():\n\treturn ${0:None}'),
  snippet('param', '@pytest.mark.parametrize("${1:value}", [${2:1, 2}])\ndef test_${3:case}($1):\n\tassert ${0:$1}'),
}, { key = 'custom-python' })
ls.add_snippets('go', {
  snippet('ife', 'if err != nil {\n\t${0:return err}\n}'),
  snippet('test', 'func Test${1:Case}(t *testing.T) {\n\t$0\n}'),
  snippet('bench', 'func Benchmark${1:Case}(b *testing.B) {\n\tfor b.Loop() {\n\t\t$0\n\t}\n}'),
  snippet(
    'table',
    [[tests := []struct {
	name string
	input ${1:int}
	want ${2:int}
}{
	{"${3:case}", ${4:1}, ${5:1}},
}
for _, tt := range tests {
	t.Run(tt.name, func(t *testing.T) {
		if got := ${6:compute}(tt.input); got != tt.want {
			t.Errorf("got %v, want %v", got, tt.want)
		}
	})
}]]
  ),
}, { key = 'custom-go' })
