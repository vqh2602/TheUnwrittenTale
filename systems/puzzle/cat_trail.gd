extends RefCounted

const ROUTE := [1,0,2]
const COUNT := 3
const FORWARD := [[false,true,true],[true,true,false],[true,false,true]]
const FRAYED := [[true,true,false],[false,true,false],[false,true,true]]
const NOTE := "Móng hướng vào lối đi ở cả ba ngã. Len ngã đầu và cuối giống nhau, ngã giữa khác. Len ngã cuối tưa như sợi dưới mái."
const HINTS := [
	"Ba vết móng nhỏ nằm ở đầu bàn chân. Loại dấu có móng quay về phía Lumi.",
	"Ở ngã cuối, tìm đầu len tưa rồi kiểm tra hướng móng.",
	"Từ ngã cuối suy ra len ngã đầu cùng kiểu. Ngã giữa phải có nút.",
	"Chọn theo thứ tự 2 → 1 → 3, rồi xác nhận."
]
