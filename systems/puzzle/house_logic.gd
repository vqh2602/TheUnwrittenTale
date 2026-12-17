extends RefCounted

const LAMPS := ["Trăng","Sao","Lá","Chuông"]
const MOON := 0
const STAR := 1
const LEAF := 2
const BELL := 3
const POT_GLYPHS := [MOON,BELL,MOON]
const POT_NOTCHED := [false,true,true]
const COLLAR_GLYPH := MOON
const COLLAR_NOTCHED := true
# Each shadow has a root and a tip. Its lamps are consecutive, root first.
const SHADOWS := [
	[[LEAF,STAR],[MOON,BELL]],
	[[STAR,BELL],[LEAF,MOON]],
	[[LEAF,BELL],[STAR,MOON]]
]
const SOLUTION := [2,LEAF,BELL,STAR,MOON]
const HINTS := [
	"Đọc mảnh khắc dưới bậu cửa rồi so cả hình lẫn vết khía của vòng cổ.",
	"Trăng có khía mới khớp vòng cổ. Chọn chậu ấy để đọc hai bóng.",
	"Mỗi bóng là một cặp liền nhau. Đọc từ gốc tới ngọn rồi đặt cặp chứa dấu Trăng ở cuối.",
	"Chọn chậu Trăng có khía. Xếp Lá → Chuông → Sao → Trăng rồi xác nhận."
]
