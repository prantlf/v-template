module template

type TemplateParams = map[string][]string

fn (m TemplateParams) has(name string) bool {
	return name in m
}

fn (m TemplateParams) get_one(name string) string {
	val := m[name]
	return if val.len > 0 {
		val[0]
	} else {
		''
	}
}

fn (m TemplateParams) get_more(name string) []string {
	return m[name]
}

// fn (m TemplateParams) get_one_opt(name string) ?string {
// 	val := m[name]
// 	return if val.len > 0 {
// 		val[0]
// 	} else {
// 		none
// 	}
// }

// fn (m TemplateParams) get_more_opt(name string) ?[]string {
// 	return if name in m {
// 		m[name]
// 	} else {
// 		none
// 	}
// }

fn test_empty() {
	t := parse_template('')!
	vars := TemplateParams{}
	out := t.generate(vars)
	assert out == ''
}

fn test_text() {
	t := parse_template('text')!
	vars := TemplateParams{}
	out := t.generate(vars)
	assert out == 'text'
}

fn test_escaped() {
	t := parse_template('\\{text}')!
	vars := TemplateParams{}
	out := t.generate(vars)
	assert out == '{text}'
}

fn test_escaped_with_before() {
	t := parse_template(' \\{')!
	vars := TemplateParams{}
	out := t.generate(vars)
	assert out == ' {'
}

fn test_escaped_with_after() {
	t := parse_template('\\{ ')!
	vars := TemplateParams{}
	out := t.generate(vars)
	assert out == '{ '
}

fn test_two_escaped() {
	t := parse_template('\\{\\{')!
	vars := TemplateParams{}
	out := t.generate(vars)
	assert out == '{{'
}

fn test_missing() {
	t := parse_template('{text}')!
	vars := TemplateParams{}
	out := t.generate(vars)
	assert out == ''
}

fn test_value() {
	t := parse_template('{text}')!
	vars := TemplateParams({
		'text': ['test']
	})
	out := t.generate(vars)
	assert out == 'test'
}

fn test_firstvalue() {
	t := parse_template('{text}')!
	vars := TemplateParams({
		'text': ['test1', 'test2']
	})
	out := t.generate(vars)
	assert out == 'test1'
}

fn test_if_false() {
	t := parse_template('{#if text}true{#end}')!
	vars := TemplateParams{}
	out := t.generate(vars)
	assert out == ''
}

fn test_if_true() {
	t := parse_template('{#if text}true{#end}')!
	vars := TemplateParams({
		'text': ['test']
	})
	out := t.generate(vars)
	assert out == 'true'
}

fn test_unless_false() {
	t := parse_template('{#unless text}true{#end}')!
	vars := TemplateParams{}
	out := t.generate(vars)
	assert out == 'true'
}

fn test_unless_true() {
	t := parse_template('{#unless text}true{#end}')!
	vars := TemplateParams({
		'text': ['test']
	})
	out := t.generate(vars)
	assert out == ''
}

fn test_nested_for() {
	t :=
		parse_template('{#for level1}{#for level2}{../#index}{../#value}{#index}{#value}{#end}{#end}')!
	vars := TemplateParams({
		'level1': ['a', 'b']
		'level2': ['c', 'd']
	})
	out := t.generate(vars)
	assert out == '1a1c1a2d2b1c2b2d'
}
