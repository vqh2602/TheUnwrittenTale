extends RefCounted

const PROLOGUE := """Ngày xưa, trong cuốn sách của Người Kể Chuyện, mỗi sáng đều bắt đầu bằng tiếng chuông làng.

Rồi một ngày, Người Kể Chuyện biến mất. Màu mực nhạt dần, những con đường rách đôi. Dân làng quên cả tên mình.

Bên bờ suối, một cô bé áo đỏ tỉnh giấc. Giữa sáu mảnh giấy lấp lánh, cô nhận ra một góc áo quen thuộc. Biết đâu, khi ghép chúng lại, cô sẽ nhớ mình là ai…"""

const CHAPTERS := [
	["I","Ngôi làng ngủ quên",""],
	["II","Khu rừng biết đi","Mỗi lần ngoảnh lại, lối mòn đã nằm dưới một tán cây khác."],
	["III","Dòng sông bị xé","Một con thuyền giấy nằm im nơi mép nước. Bờ bên kia đã trôi đi đâu?"],
	["IV","Thị trấn đồng hồ","Kim phút dừng giữa hai vạch mực. Cả thị trấn chờ một tiếng tích tắc."],
	["V","Thung lũng nấm khổng lồ","Dưới tán nấm cao hơn mái nhà, một cánh cửa bé bằng chiếc lá hé mở."],
	["VI","Ngọn núi mùa đông","Trên đỉnh núi, tuyết phủ kín con đường đón nắng mai."],
	["VII","Quần đảo trên mây","Gió lật một góc trời. Những hòn đảo giấy chầm chậm xoay mình."],
	["VIII","Vương quốc dưới nước","Sau làn nước xanh, những ô cửa sổ thấp thoáng giữa dòng chảy."],
	["IX","Khu rừng không có bóng","Nắng đã lên cao. Dưới chân cây, chẳng có một chiếc bóng nào."],
	["X","Thư viện ký ức","Có tiếng lật giấy giữa những giá sách vắng người."],
	["XI","Thế giới bị tẩy xóa","Con đường mờ dần, chỉ còn những vụn tẩy nhỏ trên nền giấy."],
	["XII","Trang sách cuối cùng","Ở cuối cuốn sách, một trang giấy vẫn đang chờ."],
]

const LEVELS := [
	{
		"id":"ch01_l001", "title":"Cô bé giấy",
		"recap":"Cô bé áp mảnh áo đỏ vào chỗ rách cuối cùng. Từ trong tranh, một cô bé giống hệt cô nhìn ra.\n\n“Lumi.” Cô đọc khẽ cái tên sau bức tranh. Dưới dòng chữ ấy là sáu chiếc đèn lồng.",
		"intro":"“Mảnh áo đỏ này… giống áo mình quá!”  Chạm nền đất để đi, hoặc chạm chim và ngôi sao.",
		"action":"Ghép tranh", "heading":"Bức chân dung bị xé",
		"rule":"Chọn hai mảnh để đổi chỗ. Nối những đường viền bị đứt.",
		"bird":"Chú chim nghiêng đầu nhìn mảnh trăng. “Trăng ở phía trên, bên trái nhỉ?”",
		"inscription":"Tên em là",
		"hints":["Hãy nhìn đường chân trời và lối đi dưới chân cô bé.","Tìm mảnh trăng, chiếc mũ đỏ và mái nhà ở hàng trên.","Đặt trăng bên trái, mũ đỏ ở giữa, mái nhà bên phải. Nối các nét xuống hàng dưới.","Đổi lần lượt các cặp ô %s."],
		"end":"“Lumi… Mình tên là Lumi.”  Nhưng sáu chiếc đèn này dẫn đi đâu?"
	},
	{
		"id":"ch01_l002", "title":"Lối đi đầu tiên",
		"recap":"Lumi nghiêng bức tranh trên mặt suối. Sáu bóng đèn lung linh theo từng gợn nước.\n\nKhi ngọn đèn cuối cùng sáng lên, một sợi chỉ vàng khâu liền hai bờ. Bên kia suối, bốn con dấu hiện trên cổng làng.",
		"intro":"Lumi nghiêng tấm tranh. Những đốm sáng trên giấy in xuống mặt suối.",
		"action":"Thắp đèn", "heading":"Sáu đốm lửa",
		"rule":"Thắp sáng cả sáu đèn. Chạm một đèn sẽ đảo cả nó và các đèn sát bên.",
		"bird":"Chú chim nhảy theo gợn nước. Lumi nhận ra mỗi đèn làm đổi cả những đèn sát bên.",
		"hints":["Nhìn những đèn đang tắt. Mỗi lượt có thể đổi nhiều đèn cùng lúc.","Đèn ở mép chỉ có một đèn hàng xóm.","Thử suy từ trái sang phải. Muốn sửa đèn vừa bỏ lại, hãy dùng đèn ngay bên phải nó.","Từ trạng thái hiện tại, chạm lần lượt đèn %s."],
		"end":"Ánh đèn khâu liền lối đi. Trên cổng hiện ra bốn con dấu."
	},
	{
		"id":"ch01_l003", "title":"Cánh cổng gãy",
		"recap":"Lumi ghé tai vào ổ khóa. Cô lần lượt chạm vào bốn con dấu, nhắc lại lời hẹn của làng.\n\nCánh cổng mở ra. Từ phía bên kia, một giọng nói cất lên. “Lumi, cháu còn nhớ tên ta không?”",
		"intro":"Lumi nghe tiếng thì thầm từ ổ khóa. “Hãy đọc đúng lời hẹn của làng.”",
		"action":"Giải mật mã", "heading":"Lời hẹn trên cổng",
		"rule":"Chọn bốn dấu theo thứ tự. Chạm lại một dấu đã chọn để rút nó ra.",
		"clues":["Lá đứng ngay trước Chuông.","Trăng đứng sau Chuông nhưng trước Sao."],
		"hints":["Đọc cả hai dòng khắc trên ổ khóa.","Tìm hai dấu phải đứng sát nhau.","Xem cặp Lá và Chuông là một khối. Sau khối đó còn Trăng và Sao.","Các bước còn lại"],
		"end":"Người lạ khẽ hỏi: “Lumi, cháu còn nhớ tên ta không?”"
	},
	{
		"id":"ch01_l004", "title":"Người hàng xóm",
		"recap":"Người hàng xóm đặt hai tách trà, rồi đưa Lumi ba chiếc áo có nhãn đã bạc trắng. Lumi đối chiếu lời kể với những món trong túi và tìm được tạp dề của bác làm vườn. Trong túi còn một gói hạt chưa gieo.",
		"intro":"“Cháu vào đi, Lumi.” Bà đặt thêm một tách trà bên chiếc ghế trống.",
		"neighbor":"“Ba chiếc áo đều mất nhãn. Cháu xem giúp ta, ai đã để lại những món này?”",
		"action":"Xem các túi áo", "heading":"Những chiếc nhãn bạc màu",
		"rule":"Chọn một chiếc áo rồi chọn người có đồ trong túi áo đó.",
		"garments":["Áo khoác","Tạp dề","Áo gile"],
		"contents":[["Vụn bánh","Khăn kẻ"],["Hạt giống","Khăn kẻ"],["Vụn bánh","Dây buộc"]],
		"owners":["Thợ bánh","Người làm vườn","Người giao thư"],
		"clues":["Tôi dùng dây để buộc túi bột.","Tôi cất hạt giống để mai gieo.","Tôi giữ khăn kẻ lau dấu mực."],
		"hints":["Nhìn các món đồ trong túi. Món nào chỉ xuất hiện đúng một lần?","Tìm người nhắc đến hạt giống. Chiếc áo của họ chỉ có thể là một trong ba chiếc.","Hai chiếc có vụn bánh. Dây buộc và khăn kẻ sẽ giúp cháu phân biệt.","Các cặp còn thiếu"],
		"end":"“Đúng chiếc tạp dề ấy rồi. Sáng mai mình đem gói hạt ra vườn nhé.”"
	},
	{
		"id":"ch01_l005", "title":"Khu vườn lộn xộn",
		"recap":"Lumi mang gói hạt ra vườn. Bác làm vườn chỉ cô cách nhìn mép bóng lá. Khi ba bóng ghép thành một giọt nước, họ tìm được dấu chỉ về phía giếng cũ.",
		"intro":"Bác làm vườn nhìn ba chiếc chậu. “Ta nhớ trên tường từng có hình một giọt nước.”",
		"neighbor":"“Cháu thử ghép các mép thẳng lại xem. Chậu xoay nghiêng sẽ cho bóng hẹp hơn.”",
		"action":"Xếp chậu", "heading":"Giọt nước trên tường",
		"rule":"Xếp chậu để ba bóng ghép thành hình giọt nước.",
		"hints":["Nhìn mép các bóng. Hình giọt nước có chóp nhọn và đáy tròn.","Đặt mảnh có hai mép thẳng ở giữa.","Để mép cong hướng ra ngoài. Xoay lá hẹp để bóng rộng ra.","Các bước còn lại"],
		"end":"“Một giọt nước!” Bác chỉ về lối cỏ cao. “Giếng cũ ở phía ấy.”"
	},
	{
		"id":"ch01_l006", "title":"Chiếc giếng cạn",
		"recap":"Lumi dùng hai chiếc bình có sức chứa 3 và 5 cốc để đong đúng 4 cốc. Nước đẩy phao lên, kéo theo chiếc gàu và gói hạt mắc bên dưới.",
		"intro":"Dưới đáy giếng còn một chiếc gàu mắc vào phao. Bác làm vườn mang đến hai chiếc bình.",
		"neighbor":"“Lỗ rót có vạch 4 cốc. Cháu dùng máng hứng cạnh giếng để múc đầy hai bình nhé.”",
		"action":"Đong nước", "heading":"Bốn cốc cho chiếc phao",
		"rule":"Đong đúng 4 cốc trong bình lớn.",
		"hints":["Bình 5 đang có bao nhiêu cốc? Bình 3 còn chỗ chứa bao nhiêu?","Thử dùng bình 3 để lấy bớt nước trong bình 5.","Nếu bình 3 đã có 2 cốc, nó chỉ nhận thêm được 1 cốc từ bình 5 đầy.","Nước đi kế tiếp"],
		"end":"Phao nổi lên. Bên dưới gàu có một gói hạt khô. “Ta tưởng đã đánh mất nó rồi.”"
	},
	{
		"id":"ch01_l007", "title":"Những bông hoa trắng",
		"recap":"Lumi gieo gói hạt tìm được dưới giếng. Những bông hoa trắng nở thành một dấu chân mèo.",
		"intro":"Bác làm vườn mở gói hạt. “Chạm tờ giấy bên trái luống để xem số nụ ở đầu mỗi hàng và cột.”",
		"neighbor":"“Mỗi số là một nhóm hoa liền nhau. Hai nhóm luôn cách nhau ít nhất một ô trống.”",
		"action":"Gieo hạt", "heading":"Luống hoa trắng",
		"rule":"Mỗi số là một nhóm ô liền nhau. Các nhóm cách nhau ít nhất một ô.",
		"hints":["So độ dài từng hàng với tổng số nụ và những ô trống bắt buộc giữa các nhóm.","Hàng 5 có 5 ô liền nhau trong 7 ô. Ba ô giữa chắc chắn có hoa.","Ở cột giữa, nhóm 3 nằm về phía dưới. Dùng các nhóm ở hàng 4–6 để xác định vị trí.","Ô cần xem lại"],
		"end":"Bốn ngón nhỏ và một đệm chân. Lumi cúi xuống. “Mèo con đã đi qua đây sao?”"
	},
	{
		"id":"ch01_l008", "title":"Mái nhà bị thủng",
		"recap":"Lumi lật những miếng ngói giấy, ghép mép và nối vân để vá mái nhà. Dưới một nếp ngói có sợi len đỏ, như thể ai đó vừa lách qua.",
		"intro":"Bà hàng xóm đưa Lumi ba miếng ngói. “Mép rách còn nguyên. Cháu thử nối các vân giấy lại xem.”",
		"neighbor":"“Để ý vân xiên ở mép. Có hai miếng đang úp mặt.”",
		"action":"Vá mái", "heading":"Ba miếng ngói giấy",
		"rule":"Kéo miếng vá lên lỗ vừa khít. Chạm ↻ để lật miếng.",
		"hints":["So mép rách trước rồi nhìn các vân xiên.","Tìm lỗ có chóp nhô cùng phía với miếng vá.","Nếu mép cong hướng ngược phía với lỗ, lật miếng rồi thử lại.","Miếng cần sửa"],
		"end":"Mái đã kín. Dưới mép ngói, Lumi nhặt được một sợi len đỏ."
	},
	{
		"id":"ch01_l009", "title":"Chú mèo đi lạc",
		"recap":"Lumi lần theo dấu chân và sợi len tưa qua ba ngã rẽ. Chú mèo núp trong chiếc giỏ sau bụi lá. Trên vòng cổ có một dấu nhỏ mà Lumi muốn đem về hỏi bà hàng xóm.",
		"intro":"Lumi đặt sợi len đỏ bên dấu chân đầu tiên. “Mèo con, em đi đâu rồi?”",
		"action":"Xem manh mối",
		"hints":["Nhìn kỹ hướng dấu móng và từng đầu sợi len.","Xem dấu ngay sát lối rẽ hiện tại.","So với dấu trên lối dẫn tới làng.","Lối đi tiếp theo"],
		"end":"Mèo con ló đầu khỏi giỏ. Lumi thấy một dấu nhỏ trên chiếc vòng cổ."
	},
	{
		"id":"ch01_l010", "title":"Ngôi nhà thức tỉnh",
		"recap":"Mặt khắc trên vòng cổ mèo giúp Lumi nhận ra chậu đúng. Cô đọc hai bóng lá rồi thắp bốn ngọn đèn. Bên ô cửa sáng, bác làm vườn bất chợt nhớ tên người bán bánh.",
		"intro":"Mèo con dừng bên bậu cửa. Bà hàng xóm nhìn mặt vòng cổ. “Dấu này giống nét khắc trên mấy chiếc chậu.”",
		"neighbor":"“Đèn xưa sáng theo từng cặp. Cháu nhìn xuống bậu cửa xem còn lời dặn nào không.”",
		"action":"Xem vòng cổ", "heading":"Ánh đèn sau cửa sổ",
		"rule":"Chọn chậu khớp vòng cổ. Đọc hai bóng, xếp bốn đèn rồi xác nhận.",
		"end":"Cửa sổ sáng lên. Bà đặt tay lên khung cửa. “Bác An… người bán bánh vẫn hay để dành cho ta một ổ.”"
	}
]
