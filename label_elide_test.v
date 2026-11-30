module vgui

// Label.elide (label.v): длинный текст не поднимает минимальную ширину метки и окна,
// а при нехватке места обрезается многоточием. Повод - строка состояния с ошибкой
// разбора, которая растягивала окно за край экрана.
//
// Запуск: SDL_VIDEODRIVER=dummy v test label_elide_test.v

const elide_long_text = 'Очень длинное сообщение об ошибке, которое заведомо не помещается в узкое окно теста целиком'

fn test_elide_min_width_does_not_depend_on_text() {
	mut t := new_test_ui(width: 300, height: 80)!
	defer {
		t.close()
	}
	plain := label(elide_long_text)
	mut el := label(elide_long_text)
	el.elide = true
	hp := measure_widget(plain, &t.win.ctx)
	he := measure_widget(el, &t.win.ctx)
	assert hp.min_w > 300 // без elide метка требует ширину всего текста
	assert he.min_w < 20 // с elide - только отступы
	assert he.w == hp.w // желаемая ширина прежняя: есть место - текст виден целиком
	assert he.min_h == hp.min_h
}

fn test_elide_keeps_window_width_and_draws_ellipsis() {
	mut t := new_test_ui(width: 300, height: 80)!
	defer {
		t.close()
	}
	mut box := create_hbox_fill()
	mut el := label(elide_long_text)
	el.elide = true
	box.add(el, flex: 1)
	t.add(box)
	t.settle(3)
	assert t.win.content_min_w < 300, 'минимальная ширина окна выросла из-за текста'
	assert t.win.ctx.screen_width == 300
	// Обрезанная строка помещается в метку и кончается многоточием
	font := t.win.ctx.get_font(.regular, 0)
	inner := el.bounds.inset(t.win.ctx.css_pad_of(voidptr(el), el.pad))
	shown := tbl_clip_text(&t.win.ctx, elide_long_text, inner.w, font)
	assert shown.ends_with('…')
	assert t.win.ctx.measure_text_with_font(shown, font).x <= inner.w
}

fn test_elide_short_text_unchanged() {
	mut t := new_test_ui(width: 300, height: 80)!
	defer {
		t.close()
	}
	font := t.win.ctx.get_font(.regular, 0)
	assert tbl_clip_text(&t.win.ctx, 'коротко', 250, font) == 'коротко'
}
