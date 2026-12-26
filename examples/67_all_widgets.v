module main

// Пример 67. Полная витрина виджетов vgui - демо-приложение, показывающее все
// виджеты библиотеки в одном окне.
//
// Вкладки окна:
//   - Основные    : Label, Button, CheckBox, RadioButton, ToggleSwitch, Slider,
//                   Spinbox, TextInput, TextArea, ComboBox, NumberField, Rating,
//                   ShortcutInput, ProgressBar, Spinner, Badge, Icon, Breadcrumbs,
//                   Separator, Tooltip, NotificationManager;
//   - Данные      : ListBox, TreeView, TableView, PropertyGrid;
//   - Текст       : CodeEditor, MarkdownView;
//   - Выбор       : DatePicker, Calendar, ColorPicker, CurveEditor;
//   - Графики     : Sparkline, PlotView, Chart, Stepper;
//   - Контейнеры  : Panel, GridLayout, Stack, Centered, Splitter, Accordion,
//                   ImageView, ImageBackground, DropZone, ContextMenu, MenuButton,
//                   WindowTitleDrag (+ безрамочное окно);
//   - Canvas      : растровый холст с инструментами (кисть, ластик, заливка);
//   - DockArea    : перетаскиваемые панели;
//   - NodeEditor  : редактор графа нод.
//
// Сверху - MenuBar (с иконками Lucide) и переключатель темы, снизу - строка
// состояния. Уведомления всплывают поверх окна (NotificationManager).
//
// Запуск (из корня репозитория):
//   ~/soft/v/v run examples/67_all_widgets.v

import math
import os
import vgui

// ThemeEntry - пункт списка тем в шапке окна.
struct ThemeEntry {
	name  string
	theme vgui.Theme
}

// BorderlessState защищает от открытия нескольких безрамочных окон подряд:
// кнопка поднимает уже открытое окно, а не создаёт новое.
@[heap]
struct BorderlessState {
mut:
	win &vgui.Window = unsafe { nil }
}

// heading - жирный заголовок раздела страницы.
fn heading(text string) &vgui.Label {
	mut l := vgui.label(text)
	l.font_style = .bold
	l.font_size = 15
	return l
}

// hint - приглушённая поясняющая подпись под виджетом.
fn hint(text string) &vgui.Label {
	mut l := vgui.label_wrap(text)
	l.color = vgui.Color{150, 155, 165, 255}
	l.font_size = 12
	return l
}

// page_box - вертикальный контейнер содержимого вкладки.
fn page_box() &vgui.VBox {
	mut v := vgui.create_vbox_fill()
	v.set_padding(12)
	v.set_spacing(10)
	return v
}

// wrapped_page - прокручиваемая страница: содержимое в ScrollBox, чтобы длинные
// разделы не вылезали за окно.
fn wrapped_page(content &vgui.Widget) &vgui.ScrollBox {
	mut sb := vgui.scroll_box(0)
	sb.add(content)
	return sb
}

// track - значение слайдера для строки состояния.
fn val_text(label string, v f32) string {
	return '${label}: ${v:.0f}'
}

// ─── Основные виджеты ───────────────────────────────────────────────────────

fn build_basics(app &vgui.App, status &vgui.Label, nm &vgui.NotificationManager) &vgui.Widget {
	mut st := unsafe { status }
	mut a := unsafe { app }

	mut content := page_box()
	mut cols := vgui.create_hbox_fill()
	cols.set_spacing(16)

	// ── Левая колонка ────────────────────────────────────────────────
	mut left := vgui.create_vbox_fill()
	left.set_spacing(6)

	left.add(heading('Button - кнопки'))
	mut btn_row1 := vgui.create_hbox_fill()
	btn_row1.set_spacing(6)
	mut b_normal := vgui.button('Normal')
	b_normal.on_click = fn [mut st] () {
		st.text = 'Нажата кнопка: Normal'
	}
	mut b_accent := vgui.button('Accent')
	b_accent.style = .accent
	b_accent.tooltip = 'Кнопка со стилем .accent и всплывающей подсказкой'
	b_accent.on_click = fn [mut st] () {
		st.text = 'Нажата кнопка: Accent'
	}
	mut b_danger := vgui.button('Danger')
	b_danger.style = .danger
	b_danger.on_click = fn [mut st] () {
		st.text = 'Нажата кнопка: Danger'
	}
	mut b_success := vgui.button('Success')
	b_success.style = .success
	b_success.on_click = fn [mut st] () {
		st.text = 'Нажата кнопка: Success'
	}
	btn_row1.add(b_normal, flex: 1)
	btn_row1.add(b_accent, flex: 1)
	btn_row1.add(b_danger, flex: 1)
	btn_row1.add(b_success, flex: 1)
	left.add(btn_row1)

	mut btn_row2 := vgui.create_hbox_fill()
	btn_row2.set_spacing(6)
	mut b_outline := vgui.button('Outline')
	b_outline.style = .outline
	mut b_flat := vgui.button('Flat')
	b_flat.style = .flat
	mut b_disabled := vgui.button('Disabled')
	b_disabled.enabled = false
	mut b_icon := vgui.button('Сохранить')
	b_icon.icon_name = 'save'
	b_icon.on_click = fn [mut st] () {
		st.text = 'Нажата кнопка с иконкой Lucide: save'
	}
	btn_row2.add(b_outline, flex: 1)
	btn_row2.add(b_flat, flex: 1)
	btn_row2.add(b_disabled, flex: 1)
	btn_row2.add(b_icon, flex: 1)
	left.add(btn_row2)

	mut btn_row3 := vgui.create_hbox_fill()
	btn_row3.set_spacing(6)
	mut b_toggle := vgui.toggle_button('Toggle: OFF')
	b_toggle.on_toggle = fn [mut st, mut b_toggle] (on bool) {
		b_toggle.text = if on { 'Toggle: ON' } else { 'Toggle: OFF' }
		st.text = 'Toggle-кнопка: ${on}'
	}
	mut b_plus := vgui.button('+')
	b_plus.tooltip = 'Кнопка с иконкой-символом'
	mut b_refresh := vgui.button('Обновить')
	b_refresh.icon_name = 'refresh-cw'
	b_refresh.style = .outline
	b_refresh.on_click = fn [mut st] () {
		st.text = 'Обновлено'
	}
	btn_row3.add(b_toggle, flex: 1)
	btn_row3.add(b_plus)
	btn_row3.add(b_refresh, flex: 1)
	btn_row3.add(vgui.create_spacer(), flex: 1)
	left.add(btn_row3)

	// CheckBox и RadioButton
	left.add(heading('CheckBox и RadioButton'))
	mut cb1 := vgui.checkbox('Автосохранение')
	cb1.set_checked(true)
	cb1.on_change = fn [mut st] (on bool) {
		st.text = 'CheckBox "Автосохранение": ${on}'
	}
	mut cb2 := vgui.checkbox('Показывать сетку')
	cb2.on_change = fn [mut st] (on bool) {
		st.text = 'CheckBox "Показывать сетку": ${on}'
	}
	mut cb_dis := vgui.checkbox('Недоступный флажок (enabled = false)')
	cb_dis.enabled = false
	left.add(cb1)
	left.add(cb2)
	left.add(cb_dis)

	mut radio_row := vgui.create_hbox_fill()
	radio_row.set_spacing(12)
	mut rb1 := vgui.radio_button('Малый')
	rb1.radio_group = 'size'
	rb1.on_change = fn [mut st] (sel bool) {
		if sel {
			st.text = 'RadioButton: выбран размер "Малый"'
		}
	}
	mut rb2 := vgui.radio_button('Средний')
	rb2.radio_group = 'size'
	rb2.set_selected(true)
	rb2.on_change = fn [mut st] (sel bool) {
		if sel {
			st.text = 'RadioButton: выбран размер "Средний"'
		}
	}
	mut rb3 := vgui.radio_button('Большой')
	rb3.radio_group = 'size'
	rb3.on_change = fn [mut st] (sel bool) {
		if sel {
			st.text = 'RadioButton: выбран размер "Большой"'
		}
	}
	radio_row.add(rb1)
	radio_row.add(rb2)
	radio_row.add(rb3)
	radio_row.add(vgui.create_spacer(), flex: 1)
	left.add(radio_row)

	// ToggleSwitch и Rating
	mut switch_row := vgui.create_hbox_fill()
	switch_row.set_spacing(12)
	mut ts1 := vgui.toggle_switch('Wi-Fi')
	ts1.set_on(true)
	ts1.on_change = fn [mut st] (on bool) {
		st.text = 'ToggleSwitch "Wi-Fi": ${on}'
	}
	mut ts2 := vgui.toggle_switch('Bluetooth')
	ts2.on_change = fn [mut st] (on bool) {
		st.text = 'ToggleSwitch "Bluetooth": ${on}'
	}
	mut ts3 := vgui.toggle_switch('Недоступен')
	ts3.enabled = false
	switch_row.add(ts1)
	switch_row.add(ts2)
	switch_row.add(ts3)
	left.add(switch_row)

	mut rating_row := vgui.create_hbox_fill()
	rating_row.set_spacing(8)
	rating_row.set_cross_align(.center)
	mut rating_lbl := vgui.label('Rating - оценка звёздами:')
	rating_lbl.valign = .middle
	mut stars := vgui.rating(value: 4)
	stars.on_change = fn [mut st] (v int) {
		st.text = 'Rating: ${v} из 5'
	}
	rating_row.add(rating_lbl)
	rating_row.add(stars)
	rating_row.add(vgui.create_spacer(), flex: 1)
	left.add(rating_row)

	// TextInput / TextArea
	left.add(heading('TextInput и TextArea'))
	mut in_row := vgui.create_hbox_fill()
	in_row.set_spacing(8)
	mut ti1 := vgui.text_input('Имя пользователя')
	ti1.set_text('Игорь')
	ti1.on_change = fn [mut st] (text string) {
		st.text = 'TextInput: "${text}"'
	}
	mut ti2 := vgui.text_input('Пароль (pw_mode)')
	ti2.pw_mode = true
	in_row.add(ti1, flex: 1)
	in_row.add(ti2, flex: 1)
	left.add(in_row)
	mut ta := vgui.text_area('Многострочный текст...')
	ta.set_text('TextArea: многострочный ввод.\nПоддерживает выделение, прокрутку и Ctrl+Z/Ctrl+Y.\n')
	ta.on_change = fn [mut st] (text string) {
		st.text = 'TextArea: ${text.len} символов'
	}
	left.add(ta, min: 76)

	// ComboBox и Spinbox
	left.add(heading('ComboBox и Spinbox'))
	mut sel_row := vgui.create_hbox_fill()
	sel_row.set_spacing(8)
	mut combo := vgui.combo_box()
	combo.placeholder = '- выберите язык -'
	combo.add_icon_item('V', vgui.item_icon('code'))
	combo.add_icon_item('Python', vgui.item_icon('file-code'))
	combo.add_icon_item('Rust', vgui.item_icon('settings'))
	combo.add_icon_item('Go', vgui.item_icon('terminal'))
	combo.set_selected(0)
	combo.on_change = fn [mut st] (idx int, text string) {
		st.text = 'ComboBox [${idx}]: ${text}'
	}
	mut spin := vgui.spinbox()
	spin.set_range(0, 100)
	spin.set_step(5)
	spin.set_value(25)
	spin.set_suffix(' px')
	spin.on_change = fn [mut st] (v int) {
		st.text = 'Spinbox: ${v} px'
	}
	sel_row.add(combo, flex: 1)
	sel_row.add(spin, flex: 1)
	left.add(sel_row)

	// NumberField и ShortcutInput
	left.add(heading('NumberField и ShortcutInput'))
	mut nf_row := vgui.create_hbox_fill()
	nf_row.set_spacing(8)
	mut nf_temp := vgui.number_field(
		value:  5500
		min:    2000
		max:    12000
		step:   50
		digits: 0
		label:  'Температура'
	)
	nf_temp.show_fill = false
	nf_temp.format = fn (v f64) string {
		return '${v:.0f} K'
	}
	nf_temp.on_commit = fn [mut st] (v f64) {
		st.text = 'NumberField: ${v:.0f} K'
	}
	mut nf_exp := vgui.number_field(
		value: 0
		min:   -5
		max:   5
		step:  0.05
		label: 'Экспозиция'
	)
	nf_exp.on_change = fn [mut st] (v f64) {
		st.text = 'NumberField "Экспозиция": ${v:.2f}'
	}
	nf_row.add(nf_temp, flex: 1)
	nf_row.add(nf_exp, flex: 1)
	left.add(nf_row)

	mut si_row := vgui.create_hbox_fill()
	si_row.set_spacing(8)
	mut si_lbl := vgui.label('ShortcutInput:')
	si_lbl.valign = .middle
	mut si := vgui.shortcut_input('Ctrl+S')
	si.reserved = ['Left', 'Right', 'Up', 'Down']
	si.on_change = fn [mut st] (s string) {
		st.text = if s.len > 0 {
			'ShortcutInput: ${s}'
		} else {
			'ShortcutInput: сочетание снято'
		}
	}
	si.on_reject = fn [mut st] (s string) {
		st.text = 'ShortcutInput: ${s} занято навигацией'
	}
	si_row.add(si_lbl)
	si_row.add(si, min: 180)
	si_row.add(hint('Щёлкните по полю и нажмите сочетание; Esc - отмена, Backspace - снять'))
	left.add(si_row)

	// ── Правая колонка ───────────────────────────────────────────────
	mut right := vgui.create_vbox_fill()
	right.set_spacing(6)

	right.add(heading('Slider и ProgressBar'))
	mut sl1 := vgui.slider_horizontal(-100, 100, 35)
	sl1.show_value = true
	sl1.on_change = fn [mut st] (v f32) {
		st.text = val_text('Slider', v)
	}
	mut sl2 := vgui.slider_horizontal(0, 100, 60)
	sl2.show_value = true
	sl2.show_ticks = true
	sl2.step = 10
	sl2.on_change = fn [mut st] (v f32) {
		st.text = 'Slider со шагом 10: ${v:.0f}%'
	}
	right.add(sl1)
	right.add(sl2)

	mut progress_row := vgui.create_hbox_fill()
	progress_row.set_spacing(14)
	progress_row.set_cross_align(.center)
	mut pb := vgui.progress_bar()
	pb.set_value(0.65)
	pb.show_text = true
	mut pb_circ := vgui.progress_circular()
	pb_circ.set_value(0.72)
	pb_circ.show_text = true
	mut pb_indet := vgui.progress_indeterminate()
	progress_row.add(pb, flex: 1)
	progress_row.add(pb_circ)
	progress_row.add(pb_indet, min: 90)
	right.add(progress_row)
	right.add(hint('ProgressBar: линейный, круговой и неопределённый; ниже - Separator (hseparator)'))
	right.add(vgui.hseparator())

	right.add(heading('Spinner, Badge и Icon'))
	mut spin_row := vgui.create_hbox_fill()
	spin_row.set_spacing(14)
	spin_row.set_cross_align(.center)
	mut sp_plain := vgui.spinner()
	mut sp_text := vgui.spinner_with_text('Загрузка...')
	mut sp_ctl := vgui.spinner()
	mut sp_btn := vgui.button('Старт / Стоп')
	sp_btn.style = .outline
	sp_btn.on_click = fn [mut st, mut sp_ctl] () {
		if sp_ctl.is_spinning() {
			sp_ctl.stop()
			st.text = 'Spinner остановлен'
		} else {
			sp_ctl.start()
			st.text = 'Spinner запущен'
		}
	}
	spin_row.add(sp_plain)
	spin_row.add(sp_text)
	spin_row.add(sp_ctl)
	spin_row.add(sp_btn)
	right.add(spin_row)

	mut badge_row := vgui.create_hbox_fill()
	badge_row.set_spacing(6)
	badge_row.set_cross_align(.center)
	mut bd_info := vgui.badge('INFO')
	bd_info.variant = .info
	mut bd_ok := vgui.badge('SUCCESS')
	bd_ok.variant = .success
	mut bd_warn := vgui.badge('WARNING')
	bd_warn.variant = .warning
	mut bd_err := vgui.badge('ERROR')
	bd_err.variant = .error
	mut bd_neutral := vgui.badge('NEUTRAL')
	bd_neutral.variant = .neutral
	mut bd_count := vgui.badge_count(42)
	mut bd_dot := vgui.badge_dot()
	bd_dot.variant = .success
	badge_row.add(bd_info)
	badge_row.add(bd_ok)
	badge_row.add(bd_warn)
	badge_row.add(bd_err)
	badge_row.add(bd_neutral)
	badge_row.add(bd_count)
	badge_row.add(bd_dot)
	badge_row.add(vgui.create_spacer(), flex: 1)
	right.add(badge_row)

	mut icon_row := vgui.create_hbox_fill()
	icon_row.set_spacing(12)
	icon_row.set_cross_align(.center)
	icon_row.add(vgui.label('Icon (Lucide):'))
	for icn in ['home', 'search', 'settings', 'heart', 'star', 'bell', 'folder', 'save'] {
		mut ic := vgui.icon(icn)
		ic.size = 22
		icon_row.add(ic)
	}
	mut ic_colored := vgui.icon('palette')
	ic_colored.size = 24
	ic_colored.color = vgui.Color{255, 167, 38, 255}
	icon_row.add(ic_colored)
	icon_row.add(vgui.create_spacer(), flex: 1)
	right.add(icon_row)

	right.add(heading('Breadcrumbs - хлебные крошки'))
	mut bc := vgui.breadcrumbs_with_items(['Главная', 'Проекты', 'vgui', 'Демо'])
	bc.on_click = fn [mut st] (idx int, text string) {
		st.text = 'Breadcrumbs: переход к "${text}" [${idx}]'
	}
	right.add(bc)
	right.add(vgui.hseparator())

	right.add(heading('NotificationManager - всплывающие уведомления'))
	mut notif_row := vgui.create_hbox_fill()
	notif_row.set_spacing(6)
	mut n_info := vgui.button('Info')
	n_info.on_click = fn [nm, mut st] () {
		st.text = 'NotificationManager: Info'
		nm.show_info('Это информационное уведомление')
	}
	mut n_ok := vgui.button('Success')
	n_ok.style = .success
	n_ok.on_click = fn [nm, mut st] () {
		st.text = 'NotificationManager: Success'
		nm.show_success('Операция выполнена успешно')
	}
	mut n_warn := vgui.button('Warning')
	n_warn.on_click = fn [nm, mut st] () {
		st.text = 'NotificationManager: Warning'
		nm.show_warning('Внимание: проверьте данные')
	}
	mut n_err := vgui.button('Error')
	n_err.style = .danger
	n_err.on_click = fn [nm, mut st] () {
		st.text = 'NotificationManager: Error'
		nm.show_error('Произошла ошибка')
	}
	mut n_title := vgui.button('С заголовком')
	n_title.style = .outline
	n_title.on_click = fn [nm, mut st] () {
		st.text = 'NotificationManager: С заголовком'
		nm.show_with_title(.info, 'Заголовок', 'Уведомление с заголовком')
	}
	notif_row.add(n_info, flex: 1)
	notif_row.add(n_ok, flex: 1)
	notif_row.add(n_warn, flex: 1)
	notif_row.add(n_err, flex: 1)
	notif_row.add(n_title, flex: 1)
	right.add(notif_row)

	right.add(heading('Tooltip'))
	mut tip_row := vgui.create_hbox_fill()
	tip_row.set_spacing(8)
	mut tip_btn := vgui.button('Наведите на меня')
	tip_btn.tooltip = 'Подсказка появляется при наведении на любой виджет с полем tooltip'
	mut tip_lbl := vgui.label('Подсказка есть и у этой метки')
	tip_lbl.tooltip = 'Label.tooltip -> TooltipManager окна'
	tip_lbl.valign = .middle
	tip_row.add(tip_btn)
	tip_row.add(tip_lbl)
	tip_row.add(vgui.create_spacer(), flex: 1)
	right.add(tip_row)

	mut swap_btn := vgui.button('Сменить тему приложения')
	swap_btn.style = .outline
	swap_btn.on_click = fn [mut a, mut st] () {
		a.set_theme(vgui.monokai_theme())
		st.text = 'Тема приложения изменена на Monokai'
	}
	right.add(swap_btn)

	cols.add(left, flex: 1)
	cols.add(right, flex: 1)
	content.add(cols)
	return wrapped_page(content)
}

// ─── Данные: ListBox, TreeView, TableView, PropertyGrid ──────────────────────

fn build_data(app &vgui.App, status &vgui.Label) &vgui.Widget {
	mut st := unsafe { status }

	mut page := page_box()
	mut row := vgui.create_hbox_fill()
	row.set_spacing(12)

	// ListBox + TreeView слева
	mut left := vgui.create_vbox_fill()
	left.set_spacing(6)
	left.add(heading('ListBox - список с иконками'))
	mut lb := vgui.list_box()
	lb.add_item_icon('Входящие', vgui.item_icon('inbox'))
	lb.add_item_icon('Отправленные', vgui.item_icon('send'))
	lb.add_item_icon('Черновики', vgui.item_icon('file-pen'))
	lb.add_item_icon('Избранное', vgui.item_icon('star'))
	lb.add_item_icon('Корзина', vgui.item_icon('trash-2'))
	lb.add_item_icon('Архив', vgui.item_icon('archive'))
	lb.add_item_icon('Спам', vgui.item_icon('triangle-alert'))
	lb.on_select = fn [mut st] (idx int, text string) {
		st.text = 'ListBox: выбрано "${text}" [${idx}]'
	}
	lb.on_dbl_click = fn [mut st] (idx int, text string) {
		st.text = 'ListBox: двойной щелчок по "${text}" [${idx}]'
	}
	left.add(lb, flex: 1)

	left.add(heading('TreeView - дерево'))
	mut tv := vgui.tree_view()
	mut project := vgui.tree_node_with('vgui', vgui.item_icon('folder'))
	mut src := vgui.tree_node_with('src', vgui.item_icon('folder'))
	src.add(vgui.tree_node_with('main.v', vgui.item_icon('file-code')))
	src.add(vgui.tree_node_with('window.v', vgui.item_icon('file-code')))
	src.add(vgui.tree_node_with('widgets.v', vgui.item_icon('file-code')))
	project.add(src)
	mut assets := vgui.tree_node_with('assets', vgui.item_icon('folder'))
	assets.add(vgui.tree_node_with('fonts', vgui.item_icon('folder')))
	assets.add(vgui.tree_node_with('logo.png', vgui.item_icon('image')))
	project.add(assets)
	project.add(vgui.tree_node_with('README.md', vgui.item_icon('file-text')))
	project.add(vgui.tree_node_with('v.mod', vgui.item_icon('package')))
	tv.add_root(project)
	tv.on_select = fn [mut st] (node &vgui.TreeNode) {
		st.text = 'TreeView: выбран узел "${node.text}"'
	}
	left.add(tv, flex: 1)

	// Таблица в центре
	mut mid := vgui.create_vbox_fill()
	mid.set_spacing(6)
	mid.add(heading('TableView - таблица с правкой ячеек'))
	mut tbl := vgui.table_view()
	tbl.editable = true
	tbl.add_column('Имя', 140)
	tbl.add_column('Возраст', 80)
	tbl.add_column_aligned('Город', 150, .left)
	tbl.add_row(['Иван', '34', 'Москва'])
	tbl.add_row(['Анна', '29', 'Казань'])
	tbl.add_row(['Пётр', '41', 'Самара'])
	tbl.add_row(['Мария', '36', 'Омск'])
	tbl.add_row(['Олег', '25', 'Тула'])
	tbl.on_select = fn [mut st, tbl] (r int, c int) {
		st.text = 'TableView: ячейка [${r}, ${c}] = "${tbl.get_cell(r, c)}"'
	}
	tbl.on_change = fn [mut st] (r int, c int, text string) {
		st.text = 'TableView: изменено [${r}, ${c}] -> "${text}"'
	}
	mid.add(tbl, flex: 1)

	// PropertyGrid справа
	mut right := vgui.create_vbox_fill()
	right.set_spacing(6)
	right.add(heading('PropertyGrid - сетка свойств'))
	mut pg := vgui.property_grid()
	pg.set_app(app)
	mut g_general := pg.add_group('Общие')
	g_general.add_string('Имя', 'Мой проект')
	g_general.add_int('Версия', 3)
	g_general.add_bool('Включён', true)
	g_general.add_choice('Тема', ['Тёмная', 'Светлая', 'Monokai'], 0)
	mut g_view := pg.add_group('Вид')
	g_view.add_color('Цвет фона', vgui.Color{30, 30, 30, 255})
	g_view.add_float('Alpha', 0.85)
	g_view.add_date('Дата сборки', 2026, 12, 27)
	mut g_paths := pg.add_group('Пути')
	g_paths.add_folder_path('Папка', '/home/igor/projects')
	g_paths.add_file_path('Иконка', 'home.png')
	right.add(pg, flex: 1)

	row.add(left, flex: 1)
	row.add(mid, flex: 2)
	row.add(right, flex: 1)
	page.add(row, flex: 1)
	return page
}

// ─── Текст: CodeEditor и MarkdownView ────────────────────────────────────────

const demo_code = 'module main

import vgui

// Пример кода на V с подсветкой синтаксиса.
fn main() {
	mut app := vgui.create_app(theme: vgui.dark_theme())!
	mut win := vgui.create_window(title: \'CodeEditor\')!
	mut btn := vgui.button(\'Нажми меня\')
	btn.on_click = fn () {
		println("clicked")
	}
	win.add_widget(btn)
	app.add_window(win)
	app.run()
}
'

const demo_markdown = '# MarkdownView

Виджет **MarkdownView** рисует заголовки, списки, цитаты и блоки кода.

## Возможности

- Заголовки разных уровней
- *Курсив*, **жирный**, `моноширинный`
- Списки и [ссылки](https://vlang.io)
- Блоки кода

> Цитата тоже поддерживается.

```v
fn hello() {
    println("Привет из MarkdownView")
}
```
'

fn build_text(status &vgui.Label) &vgui.Widget {
	mut st := unsafe { status }

	mut row := vgui.create_hbox_fill()
	row.set_padding(12)
	row.set_spacing(12)

	mut left := vgui.create_vbox_fill()
	left.set_spacing(6)
	left.add(heading('CodeEditor - редактор кода с подсветкой V'))
	mut ed := vgui.code_editor()
	ed.set_highlighter(vgui.v_highlighter())
	ed.show_line_numbers = true
	ed.set_text(demo_code)
	ed.on_change = fn [mut st, mut ed] () {
		st.text = 'CodeEditor: строк ${ed.get_line_count()}'
	}
	left.add(ed, flex: 1)
	left.add(hint('Номера строк, выделение, Ctrl+Z / Ctrl+Y и подсветка синтаксиса V'))

	mut right := vgui.create_vbox_fill()
	right.set_spacing(6)
	right.add(heading('MarkdownView - просмотр Markdown'))
	mut md := vgui.markdown_view_with_text(demo_markdown)
	md.on_link_click = fn [mut st] (url string) {
		st.text = 'MarkdownView: ссылка ${url}'
	}
	right.add(md, flex: 1)
	right.add(hint('Щелчок по ссылке показывает URL в строке состояния'))

	row.add(left, flex: 1)
	row.add(right, flex: 1)
	return row
}

// ─── Выбор: DatePicker, Calendar, ColorPicker, CurveEditor ───────────────────

fn build_pickers(status &vgui.Label) &vgui.Widget {
	mut st := unsafe { status }

	mut content := page_box()
	mut row := vgui.create_hbox_fill()
	row.set_spacing(16)

	mut left := vgui.create_vbox_fill()
	left.set_spacing(6)
	left.add(heading('DatePicker - выбор даты'))
	mut dp := vgui.date_picker_ymd(2026, 12, 27)
	mut date_lbl := vgui.label('Дата: 27.12.2026')
	dp.on_change = fn [mut st, mut date_lbl] (y int, m int, d int) {
		t := '${d:02d}.${m:02d}.${y}'
		date_lbl.text = 'Дата: ${t}'
		st.text = 'DatePicker: ${t}'
	}
	left.add(dp)
	left.add(date_lbl)
	left.add(hint('Щелчок по полю открывает календарь в диалоге'))

	left.add(heading('Calendar - календарь как отдельный виджет'))
	mut cal := vgui.calendar_new()
	cal.set_date(2026, 12, 27)
	cal.on_select = fn [mut st] (y int, m int, d int) {
		st.text = 'Calendar: выбрано ${d:02d}.${m:02d}.${y}'
	}
	left.add(cal, min: 270)
	left.add(hint('Месячный вид; щелчок по заголовку переключает на годовой'))

	mut right := vgui.create_vbox_fill()
	right.set_spacing(6)
	right.add(heading('ColorPicker - выбор цвета'))
	mut cp := vgui.color_picker_with_color(vgui.Color{66, 165, 245, 255})
	cp.show_alpha = true
	mut color_lbl := vgui.label('Текущий цвет: #42A5F5')
	cp.on_change = fn [mut st, mut color_lbl] (c vgui.Color) {
		s := 'rgba(${c.r}, ${c.g}, ${c.b}, ${c.a})'
		color_lbl.text = 'Текущий цвет: ${s}'
		st.text = 'ColorPicker: ${s}'
	}
	right.add(cp)
	right.add(color_lbl)

	right.add(heading('CurveEditor - редактор тональной кривой'))
	mut ce := vgui.curve_editor()
	mut hist := []f32{len: 64}
	for i in 0 .. 64 {
		t := f32(i) / 63.0
		hist[i] = 0.2 + 0.7 * t * (1 - t) * 4 * t
	}
	ce.histogram = hist
	ce.add_ghost([vgui.CurvePoint{0, 0}, vgui.CurvePoint{0.5, 0.35}, vgui.CurvePoint{1, 1}],
		vgui.Color{220, 70, 70, 160})
	ce.set_points([vgui.CurvePoint{0, 0}, vgui.CurvePoint{0.25, 0.2}, vgui.CurvePoint{0.75, 0.85},
		vgui.CurvePoint{1, 1}])
	mut curve_lbl := vgui.label('y(0.5) = ${ce.value(0.5):.3f}')
	ce.on_release = fn [mut st, mut ce, mut curve_lbl] () {
		curve_lbl.text = 'y(0.5) = ${ce.value(0.5):.3f}'
		st.text = 'CurveEditor: ${curve_lbl.text}'
	}
	right.add(ce, min: 230)
	right.add(curve_lbl)
	right.add(hint('ЛКМ - тянуть/добавить точку, ПКМ - удалить, двойной щелчок - сброс'))

	row.add(left, flex: 1)
	row.add(right, flex: 1)
	content.add(row)
	return wrapped_page(content)
}

// ─── Графики: Sparkline, PlotView, Chart, Stepper ────────────────────────────

fn f_sin(x f32) f32 {
	return f32(math.sin(x))
}

fn f_cos(x f32) f32 {
	return f32(math.cos(x))
}

fn f_damped(x f32) f32 {
	return f32(math.cos(x * 2) * math.exp(-math.abs(x) / 4))
}

fn build_charts(status &vgui.Label) &vgui.Widget {
	mut st := unsafe { status }

	mut content := page_box()

	content.add(heading('Sparkline - компактный график последних значений'))
	mut sp1 := vgui.sparkline(capacity: 60, max_value: 100)
	sp1.format = fn (v f32) string {
		return '${v:.0f}%'
	}
	sp1.add_series('CPU', vgui.chart_auto_color)
	for i in 0 .. 60 {
		sp1.push(0, f32(55 + 38 * math.sin(f64(i) * 0.3)))
	}
	sp1.show_grid = true
	sp1.show_frame = true
	sp1.show_scale = true
	sp1.show_last = true
	content.add(sp1, min: 80)

	mut sp2 := vgui.sparkline(capacity: 80)
	sp2.format = fn (v f32) string {
		return '${v:.1f} MB/s'
	}
	sp2.add_series('Приём', vgui.chart_auto_color)
	sp2.add_series('Отдача', vgui.chart_auto_color)
	for i in 0 .. 80 {
		sp2.push(0, f32(600 + 350 * math.sin(f64(i) * 0.21)))
		sp2.push(1, f32(140 + 70 * math.cos(f64(i) * 0.17)))
	}
	sp2.show_grid = true
	sp2.show_frame = true
	sp2.show_last = true
	content.add(sp2, min: 80)

	content.add(heading('PlotView и Chart - линии и области'))
	mut row1 := vgui.create_hbox_fill()
	row1.set_spacing(12)
	mut plot := vgui.plot_view()
	plot.add_function_named('sin(x)', f_sin, vgui.Color{66, 165, 245, 255})
	plot.add_function_named('cos(x)', f_cos, vgui.Color{255, 120, 0, 255})
	plot.add_function_named('damped cos', f_damped, vgui.Color{236, 64, 122, 255})
	pts := vgui.make_points([f32(-6), -3, 0, 3, 6], [f32(-1), 1, 0, 1, -1])
	plot.add_points_with_markers(pts, vgui.Color{72, 199, 142, 255}, 4)
	plot.set_range(-2 * math.pi, 2 * math.pi, -1.5, 1.5)

	months := ['Янв', 'Фев', 'Мар', 'Апр', 'Май', 'Июн', 'Июл', 'Авг',
		'Сен', 'Окт', 'Ноя', 'Дек']
	mut lines := vgui.chart(title: 'Посетители', categories: months)
	lines.y_title = 'тыс.'
	lines.add_series('Органика', .area, [f32(12), 15, 14, 19, 23, 26, 25, 29, 27, 31, 35,
		38])
	lines.add_series('Реклама', .line, [f32(5), 7, 9, 8, 11, 10, 13, 14, 12, 15, 16, 18])
	lines.on_click = fn [mut st] (s int, i int) {
		st.text = 'Chart: щелчок по серии ${s}, точка ${i}'
	}

	row1.add(plot, flex: 1)
	row1.add(lines, flex: 1)
	content.add(row1)

	content.add(heading('Chart - столбцы и круговая диаграмма'))
	mut row2 := vgui.create_hbox_fill()
	row2.set_spacing(12)
	mut bars := vgui.chart(
		title:      'Продажи по кварталам'
		categories: ['Q1', 'Q2', 'Q3', 'Q4']
	)
	bars.add_series('Техника', .bar, [f32(32), 45, 38, 52])
	bars.add_series('Софт', .bar, [f32(21), 28, 35, 41])
	bars.add_series('Услуги', .bar, [f32(12), 15, 19, 22])
	mut stacked := vgui.button('Стопкой')
	stacked.style = .outline
	stacked.on_click = fn [mut st, mut bars] () {
		bars.set_stacked(!bars.stacked)
		st.text = if bars.stacked {
			'Chart: столбцы стопкой'
		} else {
			'Chart: столбцы рядом'
		}
	}
	mut shuffle := vgui.button('Новые данные')
	shuffle.on_click = fn [mut st, mut bars] () {
		bars.set_values(0, [f32(20) + f32((st.text.len * 7) % 30), 40, 30, 50])
		bars.set_values(1, [f32(18), f32(24) + f32(st.text.len % 12), 33, 44])
		bars.set_values(2, [f32(14), f32(18), f32(23), f32(28)])
		st.text = 'Chart: данные обновлены с плавным переходом'
	}
	mut bars_col := vgui.create_vbox_fill()
	bars_col.set_spacing(6)
	mut bars_btns := vgui.create_hbox_fill()
	bars_btns.set_spacing(6)
	bars_btns.add(stacked)
	bars_btns.add(shuffle)
	bars_btns.add(vgui.create_spacer(), flex: 1)
	bars_col.add(bars_btns)
	bars_col.add(bars, flex: 1)

	mut pie := vgui.chart(
		mode:       .pie
		title:      'Трафик по приложениям'
		categories: ['Видео', 'Веб', 'Игры', 'Обновления', 'Другое']
	)
	pie.legend_pos = .bottom
	pie.add_series('Доля', .bar, [f32(48), 22, 14, 9, 7])
	mut donut := vgui.chart(
		mode:       .donut
		title:      'Диск'
		categories: ['Система', 'Фото', 'Видео', 'Свободно']
	)
	donut.legend_pos = .right
	donut.center_text = '512 GB'
	donut.format = fn (v f32) string {
		return '${v:.0f} GB'
	}
	donut.add_series('Диск', .bar, [f32(64), 180, 150, 118])
	mut pie_col := vgui.create_vbox_fill()
	pie_col.set_spacing(6)
	pie_col.add(pie, flex: 1)
	pie_col.add(donut, flex: 1)

	row2.add(bars_col, flex: 1)
	row2.add(pie_col, flex: 1)
	content.add(row2)

	content.add(heading('Stepper - индикатор шагов мастера'))
	mut stepper := vgui.stepper(
		steps: ['Выбор', 'Настройка', 'Сборка', 'Готово']
	)
	stepper.set_state(0, .done)
	stepper.set_note(0, '12 файлов')
	stepper.set_state(1, .warning)
	stepper.set_note(1, 'настройки изменены')
	stepper.set_state(2, .pending)
	stepper.set_state(3, .locked)
	stepper.set_optional(2, true)
	stepper.set_current(1)
	stepper.on_change = fn [mut st, mut stepper] (i int) {
		st.text = 'Stepper: текущий шаг ${i + 1} из ${stepper.count()}'
	}
	content.add(stepper)
	content.add(hint('Состояния шагов: done, warning, pending, locked; необязательный шаг помечен отдельно'))

	return wrapped_page(content)
}

// ─── Контейнеры и оформление ─────────────────────────────────────────────────

fn build_containers(app &vgui.App, ctx_menu &vgui.ContextMenu, borderless &BorderlessState,
	status &vgui.Label) &vgui.Widget {
	mut st := unsafe { status }
	mut a := unsafe { app }
	mut bl := unsafe { borderless }
	assets_dir := os.join_path(os.dir(@FILE), '..', 'assets')
	icons_dir := os.join_path(assets_dir, 'icons')

	mut content := page_box()

	// Panel / Centered / Stack
	content.add(heading('Panel, Centered и Stack'))
	mut row1 := vgui.create_hbox_fill()
	row1.set_spacing(12)

	mut panel_lbl := vgui.label_wrap('Panel: фон, рамка, скругление и padding вокруг одного ребёнка.')
	panel_lbl.valign = .middle
	panel_lbl.align = .center
	mut panel := vgui.panel()
	panel.set_child(panel_lbl)
	panel.pad = 10
	panel.bg = vgui.Color{42, 62, 92, 255}
	panel.border = vgui.Color{96, 145, 210, 255}
	panel.radius = 10

	mut cent_lbl := vgui.label_wrap('Centered: карточка 220x100 всегда по центру.')
	cent_lbl.align = .center
	cent_lbl.valign = .middle
	cent_lbl.color = vgui.Color{255, 255, 255, 255}
	mut cent_panel := vgui.panel()
	cent_panel.set_child(cent_lbl)
	cent_panel.pad = 8
	cent_panel.bg = vgui.Color{46, 125, 50, 255}
	cent_panel.radius = 8
	mut centered := vgui.create_centered_fill(220, 100)
	centered.set_child(cent_panel)

	mut stack_bg := vgui.label('Stack: нижний слой')
	stack_bg.align = .center
	stack_bg.valign = .middle
	stack_bg.color = vgui.Color{255, 255, 255, 255}
	mut stack_panel := vgui.panel()
	stack_panel.set_child(stack_bg)
	stack_panel.bg = vgui.Color{21, 101, 192, 255}
	mut stack_top := vgui.create_vbox_fill()
	mut stack_badge_row := vgui.create_hbox_fill()
	stack_badge_row.add(vgui.create_spacer(), flex: 1)
	mut stack_badge := vgui.badge_count(7)
	stack_badge_row.add(stack_badge)
	stack_top.add(stack_badge_row)
	stack_top.add(vgui.create_spacer(), flex: 1)
	mut stack := vgui.stack()
	stack.add(stack_panel)
	stack.add(stack_top)

	row1.add(panel, flex: 1)
	row1.add(centered, flex: 1)
	row1.add(stack, flex: 1)
	content.add(row1)

	// GridLayout
	content.add(heading('GridLayout - сетка с объединением ячеек'))
	mut grid := vgui.create_grid(4, 3)
	grid.set_spacing(6, 6)
	grid.set_padding(4)
	for i in 0 .. 4 {
		grid.set_col_weight(i, 1)
	}
	for i in 0 .. 3 {
		grid.set_row_weight(i, 1)
	}
	for r in 0 .. 3 {
		for c in 0 .. 4 {
			if r == 2 && c >= 1 && c <= 2 {
				continue
			}
			name := '${r},${c}'
			mut cell_btn := vgui.button(name)
			cell_btn.on_click = fn [mut st, name] () {
				st.text = 'GridLayout: нажата кнопка ${name}'
			}
			if r == 2 && c == 0 {
				mut wide := vgui.button('col_span = 2 + 1?')
				wide.style = .accent
				wide.on_click = fn [mut st] () {
					st.text = 'GridLayout: широкая кнопка'
				}
				// объединяем колонки 0..1 и оставляем 2..3 занятыми
				grid.add_span(wide, 2, 0, 1, 2)
				mut right_btn := vgui.button('2,3')
				grid.add(right_btn, 2, 3)
				continue
			}
			grid.add(cell_btn, r, c)
		}
	}
	content.add(grid, min: 180)

	// Splitter
	content.add(heading('Splitter - перетаскиваемая граница'))
	mut sp_l := vgui.label('Левая панель')
	sp_l.align = .center
	sp_l.valign = .middle
	mut sp_left := vgui.panel()
	sp_left.set_child(sp_l)
	sp_left.bg = vgui.Color{40, 53, 70, 255}
	mut sp_r := vgui.label('Правая панель')
	sp_r.align = .center
	sp_r.valign = .middle
	mut sp_right := vgui.panel()
	sp_right.set_child(sp_r)
	sp_right.bg = vgui.Color{40, 70, 53, 255}
	mut splitter := vgui.splitter_horizontal()
	splitter.set_first(sp_left)
	splitter.set_second(sp_right)
	splitter.set_ratio(0.35)
	splitter.on_resize = fn [mut st] (ratio f32) {
		st.text = 'Splitter: доля левой панели ${ratio:.2f}'
	}
	content.add(splitter, min: 130)

	// Accordion
	content.add(heading('Accordion - разворачиваемые секции'))
	mut acc := vgui.accordion_single()
	mut acc_general := vgui.create_vbox_fill()
	acc_general.set_padding(8)
	acc_general.set_spacing(4)
	acc_general.add(vgui.checkbox('Автозапуск'))
	acc_general.add(vgui.checkbox('Проверять обновления'))
	mut acc_view := vgui.create_vbox_fill()
	acc_view.set_padding(8)
	acc_view.set_spacing(4)
	acc_view.add(vgui.toggle_switch('Тёмная тема'))
	acc_view.add(vgui.label('Параметры отображения'))
	mut acc_about := vgui.label_wrap('Accordion: одновременно открыта только одна секция (single).')
	acc.add_section_expanded('Общие', acc_general)
	acc.add_section('Вид', acc_view)
	acc.add_section('О программе', acc_about)
	acc.on_change = fn [mut st] (idx int, expanded bool) {
		st.text = 'Accordion: секция ${idx}, открыта = ${expanded}'
	}
	content.add(acc, min: 170)

	// ImageView, ImageBackground, DropZone
	content.add(heading('ImageView, ImageBackground и DropZone'))
	mut row3 := vgui.create_hbox_fill()
	row3.set_spacing(12)
	mut iv_col := vgui.create_vbox_fill()
	iv_col.set_spacing(4)
	mut iv := vgui.image_view_file(os.join_path(icons_dir, 'home.png'))
	iv.set_mode(.fit)
	iv.border_color = vgui.Color{80, 80, 80, 255}
	mut iv_row := vgui.create_hbox_fill()
	iv_row.set_spacing(4)
	mut iv_zin := vgui.button('+')
	iv_zin.style = .outline
	iv_zin.on_click = fn [mut iv] () {
		iv.zoom_in()
	}
	mut iv_zout := vgui.button('-')
	iv_zout.style = .outline
	iv_zout.on_click = fn [mut iv] () {
		iv.zoom_out()
	}
	mut iv_reset := vgui.button('Сброс')
	iv_reset.style = .outline
	iv_reset.on_click = fn [mut iv] () {
		iv.reset_zoom()
	}
	iv_row.add(iv_zin, flex: 1)
	iv_row.add(iv_zout, flex: 1)
	iv_row.add(iv_reset, flex: 1)
	iv_col.add(iv, flex: 1)
	iv_col.add(iv_row)

	mut bann_col := vgui.create_vbox_fill()
	bann_col.set_spacing(4)
	mut banner := vgui.image_background_file(os.join_path(icons_dir, 'IMG_1663.jpg'))
	banner.mode = .fill
	banner.bg_color = vgui.Color{40, 44, 52, 230}
	bann_col.add(banner, flex: 1)
	mut banner_lbl := vgui.label('ImageBackground: виджет-баннер (.fill)')
	banner_lbl.valign = .middle
	bann_col.add(banner_lbl)

	mut dz_col := vgui.create_vbox_fill()
	dz_col.set_spacing(4)
	mut dz := vgui.drop_zone('Перетащите файл сюда\nили щёлкните для выбора')
	dz.click_to_browse = true
	dz.on_drop_file = fn [mut st] (path string) {
		st.text = 'DropZone: файл ${path}'
	}
	dz.on_drop_text = fn [mut st] (text string) {
		st.text = 'DropZone: текст "${text}"'
	}
	dz_col.add(dz, flex: 1)
	mut dz_lbl := vgui.label('DropZone: drag-and-drop файлов и текста')
	dz_lbl.valign = .middle
	dz_col.add(dz_lbl)

	row3.add(iv_col, flex: 1)
	row3.add(bann_col, flex: 1)
	row3.add(dz_col, flex: 1)
	content.add(row3, min: 210)

	// MenuButton
	content.add(heading('MenuButton - кнопка с выпадающим меню'))
	mut mb := vgui.menu_button('Действия')
	mb.set_icon(vgui.item_icon('list'))
	mut mb_new := vgui.menu_action_lucide('Создать', 'file-plus')
	mb_new.shortcut = 'Ctrl+N'
	mb_new.on_click = fn [mut st] () {
		st.text = 'MenuButton: Создать'
	}
	mut mb_open := vgui.menu_action_lucide('Открыть...', 'folder-open')
	mb_open.on_click = fn [mut st] () {
		st.text = 'MenuButton: Открыть'
	}
	mut mb_save := vgui.menu_action_lucide('Сохранить', 'save')
	mb_save.shortcut = 'Ctrl+S'
	mb_save.on_click = fn [mut st] () {
		st.text = 'MenuButton: Сохранить'
	}
	mb.add(mb_new)
	mb.add(mb_open)
	mb.add_separator()
	mb.add(mb_save)
	mut mb_row := vgui.create_hbox_fill()
	mb_row.set_spacing(8)
	mb_row.add(mb)
	mb_row.add(vgui.create_spacer(), flex: 1)
	content.add(mb_row)

	// ContextMenu
	content.add(heading('ContextMenu - контекстное меню по правому клику'))
	mut ctx_target := vgui.label('Правый клик в этой области (ContextMenu)')
	ctx_target.align = .center
	ctx_target.valign = .middle
	mut ctx_panel := vgui.panel()
	ctx_panel.set_child(ctx_target)
	ctx_panel.pad = 14
	ctx_panel.tooltip = 'Щёлкните правой кнопкой мыши'
	ctx_menu.attach(ctx_panel)
	content.add(ctx_panel, min: 60)

	// WindowTitleDrag + безрамочное окно
	content.add(heading('WindowTitleDrag - строка заголовка безрамочного окна'))
	mut wtd_lbl := vgui.label('WindowTitleDrag: за эту строку можно тащить безрамочное окно')
	wtd_lbl.valign = .middle
	wtd_lbl.color = vgui.Color{230, 230, 235, 255}
	mut wtd_btn := vgui.button('Кнопка')
	wtd_btn.style = .outline
	mut title_drag := vgui.window_title_drag()
	title_drag.set_bg(vgui.Color{44, 50, 62, 255})
	title_drag.set_padding(8)
	title_drag.set_spacing(6)
	title_drag.add(wtd_lbl, flex: 1)
	title_drag.add(wtd_btn)
	content.add(title_drag)
	mut borderless_btn := vgui.button('Открыть безрамочное окно (WindowTitleDrag)')
	borderless_btn.style = .accent
	borderless_btn.on_click = fn [mut st, mut a, mut bl] () {
		open_borderless_window(mut a, mut bl)
		st.text = 'Открыто безрамочное окно: потяните его за строку заголовка'
	}
	content.add(borderless_btn)

	return wrapped_page(content)
}

// open_borderless_window открывает (или поднимает уже открытое) безрамочное окно
// с собственной строкой заголовка на WindowTitleDrag.
fn open_borderless_window(mut app vgui.App, mut state BorderlessState) {
	if !isnil(state.win) && state.win.open {
		state.win.raise()
		return
	}
	mut win := vgui.create_window(
		title:      'Безрамочное окно - WindowTitleDrag'
		width:      560
		height:     300
		min_width:  320
		min_height: 200
	) or { return }
	mut title := vgui.label('  Безрамочное окно - свои кнопки и перетаскивание')
	title.valign = .middle
	title.color = vgui.Color{230, 230, 235, 255}
	mut btn_min := vgui.button('_')
	btn_min.style = .outline
	btn_min.on_click = fn [mut win] () {
		win.minimize()
	}
	mut btn_max := vgui.button('[ ]')
	btn_max.style = .outline
	mut maximized := false
	btn_max.on_click = fn [mut win, mut btn_max, mut maximized] () {
		if maximized {
			win.restore()
			btn_max.text = '[ ]'
		} else {
			win.maximize()
			btn_max.text = ']['
		}
		maximized = !maximized
	}
	mut btn_close := vgui.button('X')
	btn_close.style = .danger
	btn_close.on_click = fn [mut win] () {
		win.close()
	}
	mut titlebar := vgui.window_title_drag()
	titlebar.set_bg(vgui.Color{38, 40, 48, 255})
	titlebar.set_padding(6)
	titlebar.set_spacing(4)
	titlebar.add(title, flex: 1)
	titlebar.add(btn_min)
	titlebar.add(btn_max)
	titlebar.add(btn_close)

	mut body_text := vgui.label_wrap('Это окно без системной рамки.\n\n' +
		'- Тяните за строку заголовка, чтобы переместить окно.\n' +
		'- Двойной щелчок по строке - развернуть/восстановить.\n' +
		'- Края окна меняют размер.\n' +
		'- Кнопки справа: свернуть, развернуть, закрыть.')
	body_text.valign = .top
	body_text.color = vgui.Color{200, 200, 205, 255}
	mut body := vgui.panel()
	body.set_child(body_text)
	body.pad = 16

	mut root := vgui.create_vbox_fill()
	root.add(titlebar)
	root.add(body, flex: 1)

	win.add_widget(root)
	win.set_borderless(true)
	app.add_window(win)
	state.win = win
}

// ─── Canvas ──────────────────────────────────────────────────────────────────

struct Pt {
	x int
	y int
}

struct CanvasState {
mut:
	tool  int // 0 - кисть, 1 - ластик, 2 - заливка
	size  int        = 6
	color vgui.Color = vgui.Color{66, 165, 245, 255}
}

fn flood_fill(mut c vgui.Canvas, sx int, sy int, col vgui.Color) {
	w := c.width
	h := c.height
	if sx < 0 || sy < 0 || sx >= w || sy >= h {
		return
	}
	start := c.get_pixel(sx, sy)
	if start == col {
		return
	}
	mut stack := []Pt{}
	stack << Pt{sx, sy}
	for stack.len > 0 {
		p := stack.pop()
		if p.x < 0 || p.y < 0 || p.x >= w || p.y >= h {
			continue
		}
		if c.get_pixel(p.x, p.y) != start {
			continue
		}
		c.set_pixel(p.x, p.y, col)
		stack << Pt{p.x + 1, p.y}
		stack << Pt{p.x - 1, p.y}
		stack << Pt{p.x, p.y + 1}
		stack << Pt{p.x, p.y - 1}
	}
}

fn build_canvas(status &vgui.Label) &vgui.Widget {
	mut st := unsafe { status }
	white := vgui.Color{250, 250, 250, 255}
	mut cs := &CanvasState{}

	mut cv := vgui.canvas(900, 560)
	cv.fill(white)
	cv.fill_circle(210, 170, 90, vgui.Color{66, 165, 245, 255})
	cv.fill_circle(340, 280, 90, vgui.Color{244, 67, 54, 255})
	cv.fill_circle(255, 230, 90, vgui.Color{72, 199, 142, 255})
	cv.draw_line(40, 460, 860, 460, vgui.Color{60, 60, 60, 255})
	cv.fill_rect(520, 120, 220, 140, vgui.Color{255, 152, 0, 255})
	cv.brush_cursor = true
	cv.brush_radius = 6

	cv.on_input = fn [mut st, mut cv, mut cs, white] (ev &vgui.CanvasInputEvent) {
		if ev.kind == .hover {
			if ev.in_image {
				p := cv.get_pixel(ev.x, ev.y)
				st.text = 'Canvas: (${ev.x}, ${ev.y})  RGB(${p.r}, ${p.g}, ${p.b})'
			}
			return
		}
		if ev.kind != .pointer_down && ev.kind != .pointer_move && ev.kind != .pointer_up {
			return
		}
		match cs.tool {
			0 {
				if ev.kind != .pointer_up {
					cv.fill_circle(ev.x, ev.y, cs.size, cs.color)
				}
			}
			1 {
				if ev.kind != .pointer_up {
					cv.fill_circle(ev.x, ev.y, cs.size, white)
				}
			}
			else {
				if ev.kind == .pointer_down {
					flood_fill(mut cv, ev.x, ev.y, cs.color)
					st.text = 'Canvas: заливка цветом RGB(${cs.color.r}, ${cs.color.g}, ${cs.color.b})'
				}
			}
		}
	}

	mut page := page_box()
	page.add(heading('Canvas - растровый холст (кисть, ластик, заливка)'))
	mut tools := vgui.create_hbox_fill()
	tools.set_spacing(6)
	mut t_brush := vgui.button('Кисть')
	mut t_eraser := vgui.button('Ластик')
	mut t_fill := vgui.button('Заливка')
	t_brush.style = .accent
	t_eraser.style = .outline
	t_fill.style = .outline
	t_brush.on_click = fn [mut st, mut cs, mut t_brush, mut t_eraser, mut t_fill] () {
		cs.tool = 0
		t_brush.style = .accent
		t_eraser.style = .outline
		t_fill.style = .outline
		st.text = 'Canvas: инструмент Кисть'
	}
	t_eraser.on_click = fn [mut st, mut cs, mut t_brush, mut t_eraser, mut t_fill] () {
		cs.tool = 1
		t_brush.style = .outline
		t_eraser.style = .accent
		t_fill.style = .outline
		st.text = 'Canvas: инструмент Ластик'
	}
	t_fill.on_click = fn [mut st, mut cs, mut t_brush, mut t_eraser, mut t_fill] () {
		cs.tool = 2
		t_brush.style = .outline
		t_eraser.style = .outline
		t_fill.style = .accent
		st.text = 'Canvas: инструмент Заливка (щелчок по области)'
	}
	mut size_lbl := vgui.label('Размер кисти: 6')
	size_lbl.valign = .middle
	mut size_sl := vgui.slider_horizontal(1, 30, 6)
	size_sl.step = 1
	size_sl.show_value = true
	size_sl.on_change = fn [mut cs, mut size_lbl, mut cv] (v f32) {
		cs.size = int(v)
		cv.brush_radius = cs.size
		size_lbl.text = 'Размер кисти: ${cs.size}'
	}
	mut clear_btn := vgui.button('Очистить')
	clear_btn.style = .outline
	clear_btn.on_click = fn [mut cv, mut st, white] () {
		cv.fill(white)
		st.text = 'Canvas: очищен'
	}
	mut invert_btn := vgui.button('Инвертировать')
	invert_btn.style = .outline
	invert_btn.on_click = fn [mut cv, mut st] () {
		for i := 0; i < cv.pixels.len; i += 4 {
			cv.pixels[i] = u8(255 - cv.pixels[i])
			cv.pixels[i + 1] = u8(255 - cv.pixels[i + 1])
			cv.pixels[i + 2] = u8(255 - cv.pixels[i + 2])
		}
		cv.mark_dirty()
		st.text = 'Canvas: цвета инвертированы'
	}
	tools.add(t_brush)
	tools.add(t_eraser)
	tools.add(t_fill)
	tools.add(vgui.create_spacer(), flex: 1)
	tools.add(size_lbl)
	tools.add(size_sl, min: 150)
	tools.add(clear_btn)
	tools.add(invert_btn)
	page.add(tools)

	// Палитра
	mut palette := vgui.create_hbox_fill()
	palette.set_spacing(6)
	mut pal_lbl := vgui.label('Цвет:')
	pal_lbl.valign = .middle
	palette.add(pal_lbl)
	palette_names := ['Синий', 'Красный', 'Зелёный', 'Оранжевый',
		'Фиолетовый', 'Чёрный']
	palette_cols := [
		vgui.Color{66, 165, 245, 255},
		vgui.Color{244, 67, 54, 255},
		vgui.Color{72, 199, 142, 255},
		vgui.Color{255, 152, 0, 255},
		vgui.Color{156, 39, 176, 255},
		vgui.Color{30, 30, 30, 255},
	]
	for i in 0 .. palette_names.len {
		pname := palette_names[i]
		pcol := palette_cols[i]
		mut pbtn := vgui.button(pname)
		pbtn.style = .outline
		pbtn.on_click = fn [mut st, mut cs, pcol, pname] () {
			cs.color = pcol
			st.text = 'Canvas: цвет ${pname}'
		}
		palette.add(pbtn, flex: 1)
	}
	page.add(palette)
	page.add(hint('ЛКМ - рисовать выбранным инструментом; наведение показывает координаты и цвет пикселя'))
	page.add(cv, flex: 1)
	return page
}

// ─── DockArea ────────────────────────────────────────────────────────────────

fn build_dock() &vgui.Widget {
	mut tree := vgui.tree_view()
	tree.editable = false
	mut proj := vgui.tree_node_with('vgui', vgui.item_icon('folder'))
	mut src := vgui.tree_node_with('src', vgui.item_icon('folder'))
	src.add(vgui.tree_node_with('dock_area.v', vgui.item_icon('file-code')))
	src.add(vgui.tree_node_with('splitter.v', vgui.item_icon('file-code')))
	src.add(vgui.tree_node_with('tab_box.v', vgui.item_icon('file-code')))
	proj.add(src)
	proj.add(vgui.tree_node_with('README.md', vgui.item_icon('file-text')))
	tree.add_root(proj)

	mut editor := vgui.code_editor()
	editor.set_highlighter(vgui.v_highlighter())
	editor.set_text('fn main() {\n\tprintln("Панели DockArea можно перетаскивать")\n}\n')

	mut notes := vgui.text_area('Заметки...')
	notes.set_text('DockArea: потяните вкладку, чтобы переставить или вынести панель.\nДвойной щелчок по вкладке - плавающее окно.\n')

	mut output := vgui.text_area('Вывод...')
	output.set_text('Сборка завершена.\n')

	mut props := vgui.property_grid()
	props.add_string('Имя', 'DockArea')
	props.add_bool('Видимая', true)
	props.add_int('Панелей', 5)

	mut files_p := vgui.dock_panel('files', 'Файлы', tree)
	files_p.icon = vgui.item_icon('folder')
	mut editor_p := vgui.dock_panel('editor', 'main.v', editor)
	editor_p.icon = vgui.item_icon('file-code')
	mut notes_p := vgui.dock_panel('notes', 'Заметки', notes)
	notes_p.icon = vgui.item_icon('file-pen')
	mut output_p := vgui.dock_panel('output', 'Вывод', output)
	output_p.icon = vgui.item_icon('terminal')
	output_p.closable = false
	mut props_p := vgui.dock_panel('props', 'Свойства', props)
	props_p.icon = vgui.item_icon('sliders-horizontal')

	mut dock := vgui.dock_area()
	dock.add_panel(editor_p)
	dock.dock(notes_p, .center, target: editor_p)
	dock.dock(files_p, .left, size: 0.22)
	dock.dock(props_p, .right, target: editor_p, size: 0.28)
	dock.dock(output_p, .bottom, target: editor_p, size: 0.28)
	dock.show_panel(editor_p)
	return dock
}

// ─── NodeEditor ──────────────────────────────────────────────────────────────

fn build_demo_graph() !&vgui.NodeGraph {
	mut g := vgui.node_graph()
	g.define_socket_type('float', vgui.Color{150, 160, 175, 255}, .circle)
	g.define_socket_type('color', vgui.Color{232, 170, 60, 255}, .circle)
	g.allow_conversion('float', 'color')

	input_col := vgui.Color{150, 80, 170, 255}
	conv_col := vgui.Color{90, 110, 130, 255}
	matte_col := vgui.Color{50, 140, 120, 255}
	output_col := vgui.Color{170, 70, 80, 255}

	g.define_node(vgui.NodeTypeDef{
		id:       'value'
		title:    'Value'
		category: 'Вход'
		color:    input_col
		inputs:   [vgui.node_socket('Value', 'float', kind: .number, number: 0.5)]
		outputs:  [vgui.node_socket('Value', 'float')]
	})!
	g.define_node(vgui.NodeTypeDef{
		id:       'math'
		title:    'Math'
		category: 'Преобразователь'
		color:    conv_col
		inputs:   [
			vgui.node_socket('Operation', 'float',
				kind:    .choice
				choices: ['Add', 'Multiply', 'Max']
			),
			vgui.node_socket('A', 'float', kind: .number, number: 0.5),
			vgui.node_socket('B', 'float', kind: .number, number: 0.5),
		]
		outputs:  [vgui.node_socket('Result', 'float')]
	})!
	g.define_node(vgui.NodeTypeDef{
		id:       'matte'
		title:    'Matte'
		category: 'Поверхность'
		color:    matte_col
		inputs:   [
			vgui.node_socket('Color', 'color', kind: .color, color: vgui.Color{204, 204, 204, 255}),
			vgui.node_socket('Roughness', 'float', kind: .number, number: 0, min: 0, max: 1),
		]
		outputs:  [vgui.node_socket('Surface', 'color')]
	})!
	g.define_node(vgui.NodeTypeDef{
		id:       'output'
		title:    'Output'
		category: 'Выход'
		color:    output_col
		inputs:   [vgui.node_socket('Color', 'color')]
	})!

	val_a := g.add_node('value', 40, 60)!
	val_b := g.add_node('value', 40, 230)!
	math_node := g.add_node('math', 270, 110)!
	matte := g.add_node('matte', 500, 110)!
	out := g.add_node('output', 730, 130)!
	g.connect(val_a, 0, math_node, 1)!
	g.connect(val_b, 0, math_node, 2)!
	g.connect(math_node, 0, matte, 0)!
	g.connect(matte, 0, out, 0)!
	g.add_frame('Демо-граф', 10, 0, 900, 360)
	return g
}

fn build_nodes(status &vgui.Label) !&vgui.Widget {
	mut st := unsafe { status }
	mut g := build_demo_graph()!
	mut ne := vgui.node_editor(g)
	ne.frame_all()
	ne.on_event = fn [mut st, mut g] (e vgui.NodeEvent) {
		st.text = 'NodeEditor: событие ${e.kind} | нод ${g.nodes().len}, связей ${g.links().len}'
	}

	mut page := vgui.create_vbox_fill()
	page.set_padding(8)
	page.set_spacing(6)
	page.add(hint('NodeEditor: тяните ноды и связи, колесо - зум, средняя кнопка - панорама, Shift+A - меню добавления нод'))
	page.add(ne, flex: 1)
	return page
}

// ─── Главная функция ─────────────────────────────────────────────────────────

fn main() {
	mut app := vgui.create_app(theme: vgui.dark_theme())!
	mut win := vgui.create_window(
		title:  'vgui - все виджеты (демо)'
		width:  1280
		height: 820
	)!

	mut status := vgui.label('Готово. Выберите вкладку и попробуйте виджеты.')
	status.color = vgui.Color{180, 185, 195, 255}

	// Уведомления поверх окна - добавляются в окно отдельным слоем.
	mut nm := vgui.notification_manager_at(.bottom_right)
	nm.notif_width = 320

	// Контекстное меню для страницы «Контейнеры» - тоже отдельный слой окна.
	mut ctx_menu := vgui.context_menu()
	mut c_cut := vgui.menu_action_lucide('Вырезать', 'scissors')
	c_cut.shortcut = 'Ctrl+X'
	c_cut.on_click = fn [mut status] () {
		status.text = 'ContextMenu: Вырезать'
	}
	mut c_copy := vgui.menu_action_lucide('Копировать', 'copy')
	c_copy.shortcut = 'Ctrl+C'
	c_copy.on_click = fn [mut status] () {
		status.text = 'ContextMenu: Копировать'
	}
	mut c_paste := vgui.menu_action_lucide('Вставить', 'clipboard-paste')
	c_paste.shortcut = 'Ctrl+V'
	c_paste.on_click = fn [mut status] () {
		status.text = 'ContextMenu: Вставить'
	}
	mut c_check := vgui.menu_checkbox('Показывать сетку', true)
	c_check.on_toggle = fn [mut status] (on bool) {
		status.text = 'ContextMenu: сетка = ${on}'
	}
	ctx_menu.add(c_cut)
	ctx_menu.add(c_copy)
	ctx_menu.add(c_paste)
	ctx_menu.add(vgui.menu_separator())
	ctx_menu.add(c_check)

	// MenuBar
	mut bar := vgui.menu_bar()
	mut m_new := vgui.menu_action_lucide('Новый', 'file-plus')
	m_new.shortcut = 'Ctrl+N'
	m_new.on_click = fn [mut status] () {
		status.text = 'Меню File -> Новый'
	}
	mut m_open := vgui.menu_action_lucide('Открыть...', 'folder-open')
	m_open.shortcut = 'Ctrl+O'
	m_open.on_click = fn [mut status] () {
		status.text = 'Меню File -> Открыть'
	}
	mut m_save := vgui.menu_action_lucide('Сохранить', 'save')
	m_save.shortcut = 'Ctrl+S'
	m_save.on_click = fn [mut status] () {
		status.text = 'Меню File -> Сохранить'
	}
	mut m_quit := vgui.menu_action_lucide('Выход', 'log-out')
	m_quit.on_click = fn [mut app] () {
		app.quit()
	}
	bar.add_menu('Файл', [m_new, m_open, m_save, vgui.menu_separator(), m_quit])
	mut m_undo := vgui.menu_action_lucide('Отменить', 'undo-2')
	m_undo.shortcut = 'Ctrl+Z'
	mut m_redo := vgui.menu_action_lucide('Повторить', 'redo-2')
	m_undo.on_click = fn [mut status] () {
		status.text = 'Меню Edit -> Отменить'
	}
	m_redo.on_click = fn [mut status] () {
		status.text = 'Меню Edit -> Повторить'
	}
	bar.add_menu('Правка', [m_undo, m_redo])
	mut m_view := vgui.menu_action_lucide('Все виджеты', 'layout-grid')
	m_view.on_click = fn [mut status] () {
		status.text = 'Меню View -> Все виджеты'
	}
	mut m_about := vgui.menu_action_lucide('О программе', 'info')
	m_about.on_click = fn [mut status] () {
		status.text = 'vgui - GUI-библиотека для V поверх SDL3'
	}
	bar.add_menu('Вид', [m_view])
	bar.add_menu('Справка', [m_about])

	// Темы для переключателя в шапке.
	themes := [
		ThemeEntry{'Dark', vgui.dark_theme()},
		ThemeEntry{'Light', vgui.light_theme()},
		ThemeEntry{'Monokai', vgui.monokai_theme()},
		ThemeEntry{'Mac OS X Aqua', vgui.mac_os_x_aqua_theme()},
		ThemeEntry{'Win11', vgui.win11_theme()},
		ThemeEntry{'KDE Breeze', vgui.kde_breeze_theme()},
	]
	mut theme_names := []string{}
	for t in themes {
		theme_names << t.name
	}
	mut theme_cb := vgui.combo_box()
	theme_cb.add_items(theme_names)
	theme_cb.set_selected(0)
	theme_cb.on_change = fn [mut app, themes, mut status] (idx int, text string) {
		app.set_theme(themes[idx].theme)
		status.text = 'Тема: ${text}'
	}

	// Шапка окна: заголовок, переключатель темы и MenuButton.
	mut header := vgui.create_hbox_fill()
	header.set_padding(8)
	header.set_spacing(8)
	mut title_lbl := vgui.label('vgui - демо всех виджетов')
	title_lbl.font_style = .bold
	title_lbl.font_size = 18
	title_lbl.valign = .middle
	mut theme_lbl := vgui.label('Тема:')
	theme_lbl.valign = .middle
	mut actions_mb := vgui.menu_button('Меню')
	actions_mb.set_icon(vgui.item_icon('menu'))
	mut ma_info := vgui.menu_action_lucide('О программе', 'info')
	ma_info.on_click = fn [mut status] () {
		status.text = 'MenuButton в шапке: О программе'
	}
	mut ma_quit := vgui.menu_action_lucide('Выход', 'log-out')
	ma_quit.on_click = fn [mut app] () {
		app.quit()
	}
	actions_mb.add(ma_info)
	actions_mb.add_separator()
	actions_mb.add(ma_quit)
	header.add(title_lbl)
	header.add(vgui.create_spacer(), flex: 1)
	header.add(theme_lbl)
	header.add(theme_cb, min: 180)
	header.add(actions_mb)

	// Вкладки со всеми виджетами.
	mut tabs := vgui.tab_box()
	tabs.add_tab_icon('Основные', vgui.item_icon('sliders-horizontal'),
		build_basics(app, status, nm))
	tabs.add_tab_icon('Данные', vgui.item_icon('table'), build_data(app, status))
	tabs.add_tab_icon('Текст', vgui.item_icon('file-text'), build_text(status))
	tabs.add_tab_icon('Выбор', vgui.item_icon('palette'), build_pickers(status))
	tabs.add_tab_icon('Графики', vgui.item_icon('chart-line'), build_charts(status))
	mut borderless := &BorderlessState{}
	tabs.add_tab_icon('Контейнеры', vgui.item_icon('layout-grid'),
		build_containers(app, ctx_menu, borderless, status))
	tabs.add_tab_icon('Canvas', vgui.item_icon('brush'), build_canvas(status))
	tabs.add_tab_icon('DockArea', vgui.item_icon('panels-top-left'), build_dock())
	tabs.add_tab_icon('NodeEditor', vgui.item_icon('workflow'), build_nodes(status)!)

	// Нижняя строка состояния.
	mut footer := vgui.create_hbox_fill()
	footer.set_padding(8)
	footer.set_spacing(8)
	status.valign = .middle
	mut footer_right := vgui.label('67_all_widgets - все виджеты vgui')
	footer_right.color = vgui.Color{130, 135, 145, 255}
	footer_right.valign = .middle
	footer.add(status, flex: 1)
	footer.add(footer_right)

	mut root := vgui.create_vbox_fill()
	root.add(bar)
	root.add(header)
	root.add(vgui.hseparator())
	root.add(tabs, flex: 1)
	root.add(vgui.hseparator())
	root.add(footer)

	win.add_widget(root)
	// Слои поверх дерева: контекстное меню и уведомления.
	win.add_widget(ctx_menu)
	win.add_widget(nm)

	app.add_window(win)
	app.run()
}
