# Puzzle System V2.0 — Hướng dẫn thiết kế câu đố

Đây là danh mục chuẩn của **The Unwritten Tale**. Đọc cùng [AGENTS.md](../../AGENTS.md) trước khi viết kịch bản, chọn cơ chế, triển khai hoặc kiểm thử màn. Giữ Godot, Lumi, thế giới giấy thủ công 3D và quy mô 12 chương × 50 màn.

**Cách dùng khi làm một màn**

1. Đọc bối cảnh chương ở mục III và kịch bản liên quan, chẳng hạn [Chương 1](../CHAPTER_01.md). Viết một câu nêu điều người chơi cần suy ra và tác động của lời giải lên thế giới giấy.
2. Tra mục I, ghi ID chính và các ID phối hợp trong hồ sơ màn. Chọn theo thao tác và quy luật thực sự cần để thắng. Không tính cảnh cầu mở, đèn sáng hay nhân vật bước đi sau khi giải là cơ chế bổ sung.
3. So với các màn liền kề. Nếu người chơi có thể lặp lại cùng một chuỗi thao tác, hãy đổi dữ kiện, quy luật hoặc quyết định cần đưa ra. Với tổ hợp, ghi đầu ra của cơ chế trước và điều kiện kích hoạt cơ chế sau.
4. Đặc tả trạng thái đầu, nước đi hợp lệ, điều kiện thắng, cách phục hồi, lời giải mẫu và bốn cấp gợi ý theo mục VII–IX. Kiểm tra bằng mục XIII trước khi cập nhật [tiến độ](../PROGRESS.md).

**Quy ước** — Giữ ổn định các mã `P001`–`P120`. Một loại có thể có nhiều biến thể. Ví dụ, chân dung Lumi là biến thể của **P073**, còn khóa bốn dấu dùng **P082**. Nếu chưa có loại phù hợp, ghi rõ quy luật của biến thể và đề xuất cách phân loại. Không tự đổi mã hay gán theo vẻ ngoài của đạo cụ.

Danh mục mô tả mục tiêu thiết kế. Một dòng mô tả chưa đủ để tính là cơ chế đã triển khai hoặc đã kiểm thử. Các giai đoạn ở mục XV là lộ trình riêng của hệ thống câu đố, triển khai theo phạm vi nhiệm vụ và các mốc chất lượng trong AGENTS.md.

## Tra nhanh theo nhóm

| Nhóm | Phạm vi | Loại câu đố |
|---|---|---|
| 01 | P001–P006 | [Thao tác giấy](#group-01) |
| 02 | P007–P012 | [Không gian](#group-02) |
| 03 | P013–P018 | [Vật lý](#group-03) |
| 04 | P019–P024 | [Ánh sáng và bóng](#group-04) |
| 05 | P025–P030 | [Nước](#group-05) |
| 06 | P031–P036 | [Thời gian](#group-06) |
| 07 | P037–P042 | [Thiên nhiên](#group-07) |
| 08 | P043–P048 | [Máy móc](#group-08) |
| 09 | P049–P054 | [Âm nhạc](#group-09) |
| 10 | P055–P060 | [Màu sắc và hội họa](#group-10) |
| 11 | P061–P066 | [Nhân vật](#group-11) |
| 12 | P067–P072 | [Thời tiết](#group-12) |
| 13 | P073–P078 | [Cốt truyện](#group-13) |
| 14 | P079–P084 | [Khám phá bí mật](#group-14) |
| 15 | P085–P090 | [Chiến thuật và logic](#group-15) |
| 16 | P091–P096 | [Thế giới trong sách](#group-16) |
| 17 | P097–P102 | [Biến đổi nâng cao](#group-17) |
| 18 | P103–P108 | [Không gian đa chiều](#group-18) |
| 19 | P109–P114 | [Kỹ thuật giấy nâng cao](#group-19) |
| 20 | P115–P120 | [Logic trừu tượng và thực tại](#group-20) |

## I. DANH MỤC 120 PUZZLE TYPES

<a id="group-01"></a>

### GROUP 01 — PAPER MANIPULATION

- P001 — Paper Folding: Gấp địa hình thành cầu, cầu thang, đường đi.
- P002 — Paper Cutting: Cắt giấy để tạo lối đi hoặc thay đổi hình dạng.
- P003 — Paper Gluing: Dán các mảnh giấy, phục hồi công trình.
- P004 — Paper Tearing: Xé lớp giấy để khám phá không gian bên dưới.
- P005 — Paper Unfolding: Mở những khu vực đang bị gấp lại.
- P006 — Pull Tab: Kéo thẻ giấy để vận hành công trình và địa hình.

<a id="group-02"></a>

### GROUP 02 — SPATIAL PUZZLE

- P007 — World Rotation: Xoay từng phần thế giới để kết nối đường đi.
- P008 — Perspective Puzzle: Thay đổi góc nhìn để kết nối vật thể.
- P009 — Layer Alignment: Căn chỉnh các lớp giấy thành hình hoàn chỉnh.
- P010 — Sliding Terrain: Trượt các khối địa hình.
- P011 — Space Swap: Hoán đổi vị trí hai khu vực.
- P012 — Impossible Path: Tạo đường đi bằng ảo giác phối cảnh.

<a id="group-03"></a>

### GROUP 03 — PHYSICS PUZZLE

- P013 — Balance Puzzle: Cân bằng trọng lượng.
- P014 — Gravity Switch: Thay đổi hướng trọng lực.
- P015 — Rolling Ball: Điều hướng viên bi hoặc vật thể lăn.
- P016 — Domino Chain: Tạo phản ứng dây chuyền.
- P017 — Momentum Puzzle: Tận dụng động lượng và quán tính.
- P018 — Structural Stability: Xây dựng công trình có kết cấu ổn định.

<a id="group-04"></a>

### GROUP 04 — LIGHT & SHADOW

- P019 — Shadow Matching: Xoay vật thể để tạo bóng đúng hình.
- P020 — Light Reflection: Xoay gương để điều hướng ánh sáng.
- P021 — Color Spectrum: Tách và kết hợp ánh sáng màu.
- P022 — Shadow Walking: Sử dụng bóng đổ làm đường đi.
- P023 — Light Activation: Chiếu sáng vật thể để kích hoạt cơ chế.
- P024 — Hidden Ink: Sử dụng ánh sáng đặc biệt để hiện manh mối.

<a id="group-05"></a>

### GROUP 05 — WATER PUZZLE

- P025 — Water Level: Nâng và hạ mực nước.
- P026 — Water Routing: Điều hướng dòng nước.
- P027 — Floating Objects: Sử dụng sức nổi để di chuyển.
- P028 — Water Pressure: Điều chỉnh áp lực nước.
- P029 — Dam Control: Điều khiển đập nước.
- P030 — Waterwheel: Sử dụng dòng nước vận hành máy móc.

<a id="group-06"></a>

### GROUP 06 — TIME PUZZLE

- P031 — Time Rewind: Đảo ngược thời gian của vật thể.
- P032 — Time Freeze: Đóng băng thời gian.
- P033 — Age Manipulation: Thay đổi tuổi và trạng thái phát triển.
- P034 — Seasonal Shift: Chuyển đổi giữa bốn mùa.
- P035 — Past & Present: Di chuyển giữa quá khứ và hiện tại.
- P036 — Time Loop: Tận dụng hành động từ vòng lặp thời gian trước.

<a id="group-07"></a>

### GROUP 07 — NATURE PUZZLE

- P037 — Plant Growth: Phát triển thực vật để tạo đường đi.
- P038 — Vine Connection: Điều hướng dây leo.
- P039 — Pollination: Dẫn ong và bướm đến đúng vị trí.
- P040 — Mushroom Bounce: Sử dụng nấm làm bệ nhảy.
- P041 — Ecosystem Balance: Khôi phục cân bằng hệ sinh thái.
- P042 — Root Network: Kết nối mạng lưới rễ cây.

<a id="group-08"></a>

### GROUP 08 — MECHANICAL PUZZLE

- P043 — Gear Connection: Lắp bánh răng truyền động.
- P044 — Pulley System: Điều khiển dây kéo và ròng rọc.
- P045 — Lever Puzzle: Kích hoạt cần gạt theo quy luật.
- P046 — Mechanical Lock: Giải khóa cơ khí nhiều tầng.
- P047 — Conveyor Puzzle: Điều hướng hệ thống băng chuyền.
- P048 — Machine Assembly: Lắp ráp máy móc từ các bộ phận rời.

<a id="group-09"></a>

### GROUP 09 — MUSICAL PUZZLE

- P049 — Melody Matching: Tái tạo giai điệu.
- P050 — Rhythm Puzzle: Tương tác theo nhịp điệu.
- P051 — Sound Direction: Xác định vị trí qua hướng âm thanh.
- P052 — Echo Puzzle: Điều hướng tiếng vọng.
- P053 — Musical Sequence: Sắp xếp nhạc cụ theo thứ tự nốt nhạc.
- P054 — Sound Activation: Sử dụng tần số âm thanh kích hoạt cơ chế.

<a id="group-10"></a>

### GROUP 10 — COLOR & DRAWING

- P055 — Color Mixing: Pha trộn màu sắc.
- P056 — Color Restoration: Khôi phục màu sắc thế giới.
- P057 — Color Connection: Kết nối các đường dẫn cùng màu.
- P058 — Magic Drawing: Vẽ vật thể thành hiện thực.
- P059 — Selective Erasing: Tẩy xóa chướng ngại vật.
- P060 — Pattern Painting: Tô họa tiết theo quy luật ẩn.

<a id="group-11"></a>

### GROUP 11 — CHARACTER PUZZLE

- P061 — NPC Guidance: Dẫn NPC đến đích.
- P062 — Animal Herding: Điều hướng các nhóm động vật.
- P063 — Character Swap: Chuyển đổi nhân vật có năng lực khác nhau.
- P064 — Mimic Behavior: Bắt chước hành vi sinh vật.
- P065 — Cooperative Puzzle: Điều khiển nhiều nhân vật phối hợp.
- P066 — Trade Chain: Trao đổi vật phẩm giữa các NPC.

<a id="group-12"></a>

### GROUP 12 — WEATHER PUZZLE

- P067 — Wind Direction: Điều khiển hướng gió.
- P068 — Wind Strength: Điều chỉnh sức gió.
- P069 — Cloud Movement: Di chuyển mây tạo đường đi và bóng râm.
- P070 — Rain Control: Điều khiển mưa và sự phát triển thực vật.
- P071 — Snow Melting: Điều hướng nhiệt để làm tan tuyết.
- P072 — Lightning Network: Kết nối mạng lưới năng lượng sét giả tưởng.

<a id="group-13"></a>

### GROUP 13 — NARRATIVE PUZZLE

- P073 — Memory Reconstruction: Ghép các mảnh ký ức.
- P074 — Story Sequencing: Sắp xếp trình tự câu chuyện.
- P075 — Dialogue Deduction: Suy luận từ hội thoại.
- P076 — Missing Page: Khôi phục trang truyện bị mất.
- P077 — Alternate Story: Thay đổi sự kiện tạo kết quả mới.
- P078 — Identity Puzzle: Khôi phục danh tính nhân vật.

<a id="group-14"></a>

### GROUP 14 — HIDDEN PUZZLE

- P079 — Hidden Object: Tìm vật thể ẩn.
- P080 — Secret Passage: Khám phá lối đi bí mật.
- P081 — Environmental Clue: Suy luận từ dấu hiệu môi trường.
- P082 — Symbol Decoding: Giải mã biểu tượng.
- P083 — Find the Difference: Tìm khác biệt giữa hai thế giới.
- P084 — Treasure Mapping: Giải mã bản đồ và tìm kho báu.

<a id="group-15"></a>

### GROUP 15 — STRATEGY & LOGIC

- P085 — Sokoban: Đẩy vật thể vào đúng vị trí.
- P086 — Limited Moves: Giải đố trong số lượt giới hạn.
- P087 — Path Planning: Lập kế hoạch đường đi.
- P088 — Tile Connection: Kết nối các ô địa hình.
- P089 — Resource Allocation: Phân bổ tài nguyên hợp lý.
- P090 — Programming Puzzle: Sắp xếp chuỗi lệnh cho nhân vật hoặc máy móc.

<a id="group-16"></a>

### GROUP 16 — STORYBOOK REALITY

- P091 — Page Turning: Lật trang sách để thay đổi thế giới.
- P092 — Page Overlapping: Chồng hai trang sách để hợp nhất địa hình.
- P093 — Paper Dimension: Di chuyển giữa mặt trước và mặt sau của giấy.
- P094 — Ink Portal: Tạo cổng dịch chuyển bằng vệt mực.
- P095 — Reality Rewrite: Thay đổi nội dung câu chuyện để biến đổi thế giới.
- P096 — World Reconstruction: Tái tạo vùng đất từ những mảnh giấy.

<a id="group-17"></a>

### GROUP 17 — ADVANCED TRANSFORMATION

- P097 — Origami Transformation: Gấp giấy thành chim, thuyền, cầu và sinh vật.
- P098 — Mirror World: Tương tác với thế giới phản chiếu.
- P099 — Scale Manipulation: Thay đổi kích thước nhân vật và vật thể.
- P100 — World Cross-section: Tách thế giới thành từng lớp địa hình.
- P101 — Magnetic Attraction: Điều khiển lực hút và đẩy.
- P102 — Optical Lens: Sử dụng thấu kính thay đổi ánh sáng và phối cảnh.

<a id="group-18"></a>

### GROUP 18 — DIMENSIONAL PUZZLE

- P103 — Invisible Path: Khám phá đường đi vô hình.
- P104 — Moving Labyrinth: Mê cung thay đổi theo hành động.
- P105 — Teleport Network: Điều hướng mạng lưới cổng dịch chuyển.
- P106 — Recursive World: Bước vào mô hình thế giới thu nhỏ bên trong thế giới.
- P107 — Dual Reality: Điều khiển hai thực tại song song.
- P108 — Dream Logic: Thay đổi quy luật vật lý trong giấc mơ.

<a id="group-19"></a>

### GROUP 19 — ADVANCED PAPER ENGINEERING

- P109 — Chain Transformation: Một vật thể biến đổi kéo theo nhiều vật thể khác.
- P110 — Temperature Transfer: Truyền nhiệt giữa các khu vực.
- P111 — Ink Flow: Điều hướng dòng mực để hoàn thiện hình vẽ.
- P112 — Thread Connection: Khâu các mảnh giấy bằng sợi chỉ.
- P113 — Paper Weaving: Đan các dải giấy thành công trình.
- P114 — Stamp Puzzle: Sử dụng con dấu để tạo vật thể.

<a id="group-20"></a>

### GROUP 20 — ABSTRACT & REALITY LOGIC

- P115 — Negative Space: Tận dụng khoảng trống giữa các vật thể.
- P116 — Silhouette Assembly: Ghép hình dựa trên đường viền.
- P117 — Emotional Puzzle: Thay đổi cảm xúc NPC để biến đổi môi trường.
- P118 — Word Manipulation: Sắp xếp từ ngữ để thay đổi quy luật.
- P119 — Cause & Effect: Thay đổi nguyên nhân để tác động kết quả.
- P120 — Rule Discovery: Tự khám phá quy luật bí mật của màn chơi.

## II. PHÂN BỔ 600 MÀN CHƠI

- 120 màn giải đố đơn cơ chế.
- 180 màn kết hợp 2 cơ chế.
- 150 màn kết hợp 3 cơ chế.
- 90 màn kết hợp 4–5 cơ chế.
- 60 màn đại giải đố nhiều giai đoạn.

Tổng cộng 600 màn, 12 chương, mỗi chương 50 màn. Mỗi màn chỉ tính một lần. Xếp 60 màn cao trào vào nhóm riêng dù sử dụng nhiều cơ chế.

Mỗi chương gồm 5 hồi:

- Màn 01–10: Giới thiệu cơ chế và khám phá.
- Màn 11–20: Mở rộng cơ chế.
- Màn 21–30: Kết hợp cơ chế cũ và mới.
- Màn 31–40: Giải đố nâng cao.
- Màn 41–50: Cao trào và giải đố tổng hợp.

Màn 10, 20, 30, 40 và 50 là Puzzle Boss. Không chiến đấu, thay vào đó là các câu đố liên hoàn có quy mô lớn.

## III. PHÂN BỔ CƠ CHẾ THEO CHƯƠNG

- Chapter 01 — Ngôi làng ngủ quên: Ghép giấy, phục hồi công trình, cơ khí, tìm đồ vật, màu sắc, NPC.
- Chapter 02 — Khu rừng biết đi: Xoay thế giới, phối cảnh, thực vật, mê cung, sinh vật.
- Chapter 03 — Dòng sông bị xé: Gấp giấy, dòng nước, sức nổi, đập nước, cối xay.
- Chapter 04 — Thị trấn đồng hồ: Thời gian, bánh răng, cơ khí, quá khứ và hiện tại.
- Chapter 05 — Thung lũng nấm khổng lồ: Kích thước, trọng lượng, thực vật, quán tính, trọng lực.
- Chapter 06 — Ngọn núi mùa đông: Bốn mùa, nhiệt độ, tuyết, ánh sáng.
- Chapter 07 — Quần đảo trên mây: Gió, trọng lực, mây, Origami, cổng dịch chuyển.
- Chapter 08 — Vương quốc dưới nước: Mực nước, áp lực, dòng chảy, sinh vật và ánh sáng.
- Chapter 09 — Khu rừng không có bóng: Bóng đổ, gương, ánh sáng, thấu kính, đường đi vô hình.
- Chapter 10 — Thư viện ký ức: Hội thoại, ký ức, lật trang, thực tại song song, câu chuyện.
- Chapter 11 — Thế giới bị tẩy xóa: Vẽ, tẩy, dòng mực, cắt giấy, khâu giấy, phục hồi thế giới.
- Chapter 12 — Trang sách cuối cùng: Tổng hợp toàn bộ cơ chế, thay đổi quy luật và quyết định kết thúc.

## IV. COMBO PUZZLE SYSTEM

Cho phép kết hợp nhiều cơ chế để tạo câu đố hoàn chỉnh.

Ví dụ:

- P001 + P026 + P030: Điều hướng nước làm quay cối xay, nâng cầu và gấp giấy tạo đường đi.
- P033 + P034 + P037: Thay đổi mùa, phát triển cây và tạo cầu tự nhiên.
- P019 + P020 + P022 + P080: Điều khiển gương và bóng đổ để mở đường bí mật.
- P014 + P067 + P097: Gấp giấy thành chim, điều khiển gió và trọng lực.
- P035 + P091 + P092 + P107: Hợp nhất hai phiên bản ngôi làng thuộc hai dòng thời gian.
- P002 + P112 + P113: Cắt, khâu và đan giấy thành công trình.
- P099 + P106 + P093: Thu nhỏ nhân vật, bước vào mô hình giấy và di chuyển giữa các chiều.
- P058 + P059 + P095: Vẽ, tẩy và thay đổi câu chuyện để phục hồi thực tại.

Mỗi cơ chế phải có khả năng kết hợp với cơ chế khác thông qua hệ thống trạng thái và sự kiện dùng chung.

## V. SIGNATURE GAMEPLAY

Các cơ chế sau phải trở thành bản sắc riêng của game:

- Paper Folding.
- Paper Cutting.
- Paper Tearing.
- Paper Gluing.
- Page Turning.
- Page Overlapping.
- Paper Dimension.
- Magic Drawing.
- Origami Transformation.
- World Cross-section.
- Recursive World.
- Reality Rewrite.
- World Reconstruction.
- Perspective Puzzle.
- Seasonal Shift.
- Shadow Walking.

Giấy không chỉ là phong cách đồ họa mà phải là quy luật vật lý, công cụ tương tác, cơ chế gameplay và một phần của cốt truyện.

## VI. PUZZLE ENGINE ARCHITECTURE

Xây dựng Puzzle Engine theo kiến trúc Modular, Component-based, Data-driven và Event-driven.

Không viết 120 hệ thống hoàn toàn độc lập. Tái sử dụng các component, hành động, điều kiện và hệ thống trạng thái.

Các module cần triển khai:

- PuzzleManager.
- PuzzleRegistry.
- PuzzleDefinition.
- PuzzleInstance.
- PuzzleStateMachine.
- PuzzleActionSystem.
- PuzzleConditionSystem.
- PuzzleEventSystem.
- PuzzleTriggerSystem.
- PuzzleDependencyGraph.
- PuzzleObjectiveSystem.
- PuzzleInteractionSystem.
- PuzzlePhysicsSystem.
- PuzzleAnimationSystem.
- PuzzleHintSystem.
- PuzzleUndoRedoSystem.
- PuzzleResetSystem.
- PuzzleCheckpointSystem.
- PuzzleValidationSystem.
- PuzzleDifficultySystem.
- PuzzleCombinationSystem.
- PuzzleSolutionTracker.
- PuzzleSaveSystem.
- PuzzleDebugTools.
- PuzzleEditor.
- AutomatedPuzzleTests.

Mỗi cơ chế phải đăng ký bằng ID duy nhất, có dữ liệu cấu hình, tham số, điều kiện kích hoạt, kết quả và sự kiện đầu ra.

Hỗ trợ thêm puzzle type mới mà không phải chỉnh sửa toàn bộ Puzzle Engine.

## VII. LEVEL DATA STANDARD

Mỗi màn chơi phải có:

- Level ID.
- Chapter ID.
- Act ID.
- Level Name.
- Story Context.
- Opening Dialogue.
- Closing Dialogue.
- Environment Definition.
- Environment Assets.
- Camera Configuration.
- Lighting Configuration.
- Character Spawn.
- NPC Definitions.
- Puzzle Types.
- Puzzle Instances.
- Initial World State.
- Interactive Objects.
- Interaction Rules.
- Puzzle Objectives.
- Activation Conditions.
- Puzzle Dependencies.
- Valid Solutions.
- Failure Conditions.
- Reset Conditions.
- Undo Support.
- Hint Levels.
- Difficulty Rating.
- Estimated Playtime.
- Animation Events.
- Sound Events.
- Completion Conditions.
- Rewards.
- Unlock Conditions.
- Save State.
- Automated Test Cases.

Không đánh dấu một màn là hoàn thành nếu chỉ có dữ liệu JSON hoặc tên màn mà chưa có gameplay thực tế.

## VIII. PUZZLE QUALITY REQUIREMENTS

Mỗi màn phải có tình huống, bố cục, mục tiêu và lời giải riêng.

Không tạo 600 màn bằng cách sao chép cùng một màn rồi thay đổi vị trí vật thể.

Không lạm dụng tìm đồ vật, kéo thả hoặc ghép hình đơn giản.

Câu đố phải gắn trực tiếp với môi trường 3D, diễn biến cốt truyện và đặc tính thế giới giấy.

Mỗi cơ chế cần có quá trình học, thử nghiệm, nâng cao và kết hợp.

Mỗi tương tác phải có phản hồi bằng animation, âm thanh và thay đổi trực quan trong môi trường.

Cho phép nhiều lời giải hợp lệ khi phù hợp.

Không để người chơi rơi vào trạng thái không thể hoàn thành màn mà không có cách phục hồi.

Hỗ trợ Undo, Redo, Reset, Restart và Checkpoint tùy theo cơ chế.

Không sử dụng độ khó giả tạo bằng cách làm manh mối quá nhỏ, điều khiển khó chịu, camera che khuất hoặc giới hạn thời gian vô lý.

Các câu đố âm thanh cần có tín hiệu trực quan thay thế. Các câu đố màu sắc cần hỗ trợ ký hiệu và họa tiết thay thế.

## IX. HINT SYSTEM

Xây dựng hệ thống gợi ý 4 cấp:

- Hint 1: Đưa ra câu hỏi định hướng.
- Hint 2: Chỉ ra khu vực hoặc vật thể liên quan.
- Hint 3: Giải thích cơ chế và hướng giải.
- Hint 4: Hiển thị lời giải từng bước khi người chơi yêu cầu.

Gợi ý phải dựa trên trạng thái hiện tại của câu đố, không hiển thị các bước người chơi đã hoàn thành.

Không bắt buộc quảng cáo hoặc trả phí để nhận gợi ý.

## X. VISUAL REQUIREMENTS

Tuân theo [AGENTS.md](../../AGENTS.md) và [hướng dẫn mỹ thuật](../ART_DIRECTION.md).

Toàn bộ câu đố phải được thể hiện bằng môi trường Handcrafted Layered Papercraft Woodland 3D.

Sử dụng:

- Layered Paper Geometry.
- Handcrafted Paper Materials.
- Visible Paper Edges.
- Paper Grain.
- Folded Paper Meshes.
- Articulated Paper Puppets.
- Layered Forest Vegetation.
- Cinematic Miniature Lighting.
- Soft Shadows.
- Paper Deformation.
- Stop-motion Inspired Animation.

Khi gấp, cắt, xé, dán, xoay hoặc phục hồi thế giới, phải có hiệu ứng hình học và animation phù hợp với giấy thật.

Không sử dụng các khối primitive, UI tạm bợ, hình hộp màu, cây low-poly thông thường hoặc ảnh nền tĩnh thay thế đồ họa chính thức.

Ưu tiên thể hiện câu đố trực tiếp trong môi trường thay vì mở các cửa sổ minigame không liên quan.

## XI. PERFORMANCE REQUIREMENTS

- Godot 4.x Stable.
- Typed GDScript.
- Mobile Renderer.
- Metal/Vulkan khi nền tảng hỗ trợ.
- C++ GDExtension chỉ khi profiling xác nhận cần thiết.
- 60 FPS ổn định trên thiết bị mục tiêu.
- 120 FPS tùy chọn trên thiết bị cao cấp.
- 30 FPS fallback.
- Frame budget 16.67 ms tại 60 FPS.
- Mục tiêu dưới 100 draw calls cho màn điển hình.
- Mục tiêu dưới 100.000 visible triangles.
- Mục tiêu RAM mobile dưới 500 MB.
- Mục tiêu tải màn dưới 2 giây.
- GPU Instancing và MultiMesh.
- Shared Materials và Texture Atlas.
- Object Pooling khi có lợi.
- Baked Lighting.
- LOD System.
- Frustum Culling.
- Adaptive Graphics Quality.
- Asynchronous Resource Loading.
- Chỉ tải màn hiện tại và tài nguyên cần thiết.
- Giải phóng tài nguyên không sử dụng.
- Ưu tiên Event-driven thay vì kiểm tra toàn bộ câu đố mỗi frame.
- Sử dụng trạng thái xác định cho logic giải đố khi có thể.
- Tránh mô phỏng vật lý phức tạp nếu có giải pháp đơn giản và ổn định hơn.
- Không đánh đổi chất lượng mỹ thuật bằng cách giản lược toàn bộ mô hình giấy.

Các chỉ tiêu hiệu năng phải được xác nhận bằng profiling trên thiết bị thực tế.

## XII. CONTENT DEVELOPMENT TOOLS

Xây dựng các công cụ tích hợp trong Godot Editor:

- Visual Level Editor.
- Visual Puzzle Editor.
- Puzzle Graph Editor.
- Dialogue Editor.
- Chapter Manager.
- Puzzle Type Registry.
- Asset Browser.
- Interaction Editor.
- Hint Editor.
- Solution Editor.
- Level Validator.
- Difficulty Analyzer.
- Performance Analyzer.
- Content Import/Export.
- Automated Test Runner.

Cho phép thiết kế màn chơi bằng cách kéo thả vật thể, cấu hình component và liên kết các node hành động, điều kiện, sự kiện.

Hỗ trợ mở rộng lên hàng nghìn màn mà không phải thay đổi kiến trúc lõi.

## XIII. AUTOMATED TESTING

Kiểm tra:

- Puzzle Type hoạt động đúng đặc tả.
- Điều kiện kích hoạt và hoàn thành.
- Tương tác giữa nhiều puzzle type.
- Trạng thái ban đầu hợp lệ.
- Khả năng giải được màn chơi.
- Lời giải tham chiếu.
- Undo và Redo.
- Reset và Restart.
- Save và Load.
- Save Migration.
- Dependency Cycle.
- Missing Assets.
- Invalid References.
- Softlock.
- Memory Leak.
- Scene Loading.
- Performance Regression.
- Touch Controls.
- Mouse and Keyboard Controls.
- Gamepad Controls khi được hỗ trợ.

Với các câu đố rời rạc, xây dựng solver kiểm tra tự động khi khả thi. Với câu đố vật lý, phối cảnh hoặc tương tác phức tạp, sử dụng lời giải tham chiếu, replay và kiểm thử thủ công.

## XIV. FOLDER STRUCTURE

Tổ chức source code theo các thư mục:

- systems/puzzle/core/
- systems/puzzle/actions/
- systems/puzzle/conditions/
- systems/puzzle/events/
- systems/puzzle/components/
- systems/puzzle/state/
- systems/puzzle/hints/
- systems/puzzle/validation/
- mechanics/paper/
- mechanics/spatial/
- mechanics/physics/
- mechanics/light/
- mechanics/water/
- mechanics/time/
- mechanics/nature/
- mechanics/mechanical/
- mechanics/music/
- mechanics/color/
- mechanics/character/
- mechanics/weather/
- mechanics/narrative/
- mechanics/hidden/
- mechanics/logic/
- mechanics/storybook/
- mechanics/transformation/
- mechanics/dimension/
- mechanics/paper_engineering/
- mechanics/reality/
- content/chapters/
- content/levels/
- content/puzzle_definitions/
- content/dialogues/
- content/solutions/
- content/hints/
- addons/puzzle_editor/
- addons/level_editor/
- tests/puzzle/
- tests/integration/
- tests/performance/
- docs/puzzle/

Tách riêng logic, dữ liệu, scene, model, material, shader, animation, texture và audio để thuận tiện bảo trì.

## XV. DEVELOPMENT ROADMAP

Phase 01 — Kiểm tra kiến trúc hiện có và xây dựng Puzzle Engine Core.

Phase 02 — Xây dựng Puzzle Registry, Action System, Condition System và Event System.

Phase 03 — Triển khai các cơ chế giấy cốt lõi.

Phase 04 — Triển khai cơ chế không gian, vật lý và tương tác môi trường.

Phase 05 — Hoàn thành các cơ chế ánh sáng, nước, thời gian, thiên nhiên và cơ khí.

Phase 06 — Hoàn thành các cơ chế âm thanh, màu sắc, nhân vật, thời tiết và câu chuyện.

Phase 07 — Triển khai các cơ chế nâng cao, thực tại song song và Storybook Reality.

Phase 08 — Hoàn thành danh mục 120 Puzzle Types.

Phase 09 — Xây dựng Puzzle Editor, Level Editor và hệ thống kiểm thử.

Phase 10 — Hoàn thành 50 màn Chapter 01.

Phase 11 — Hoàn thành 550 màn của 11 chương còn lại.

Phase 12 — Kiểm thử tổng thể, cân bằng độ khó, tối ưu hiệu năng và hoàn thiện phát hành.

Thực hiện từng vertical slice hoàn chỉnh và kiểm thử khả năng kết hợp cơ chế trước khi mở rộng sản xuất nội dung hàng loạt.

## XVI. PROGRESS TRACKING

Duy trì docs/PROGRESS.md với các bộ đếm:

- Puzzle Types Designed: 0/120.
- Puzzle Types Implemented: 0/120.
- Puzzle Types Tested: 0/120.
- Puzzle Groups Completed: 0/20.
- Level Stories Designed: 0/600.
- Level Layouts Designed: 0/600.
- Level Assets Completed: 0/600.
- Levels Implemented: 0/600.
- Fully Playable Levels: 0/600.
- Validated Solutions: 0/600.
- Levels Passed QA: 0/600.
- Puzzle Bosses Completed: 0/60.
- Chapters Completed: 0/12.
- Endings Completed: 0/3.

Các bộ đếm trên là mẫu khởi tạo. Kiểm tra repository và cập nhật theo tiến độ thực tế, không ghi đè tiến độ đã có.

Chỉ tăng bộ đếm khi công việc tương ứng thực sự được hoàn thành và có bằng chứng kiểm thử.

## XVII. AGENT EXECUTION RULES

Đọc toàn bộ AGENTS.md, ART_DIRECTION.md, ảnh tham chiếu và source code hiện có trước khi thực hiện.

Duy trì danh mục 120 loại tại chính tệp này. AGENTS.md trỏ đến đây để tránh có hai bản danh mục khác nhau.

Chủ động phân tích, thiết kế, viết code, tạo scene, xây dựng asset, chạy game, kiểm thử, profiling và sửa lỗi.

Khi nhiệm vụ yêu cầu triển khai, kiểm tra tính năng trong game. Khi nhiệm vụ chỉ yêu cầu tài liệu, giữ nguyên mã game.

Không phá vỡ tính năng hiện có.

Không thay đổi engine hoặc phong cách đồ họa đã thống nhất.

Không sử dụng engine, SDK, asset hoặc plugin yêu cầu trả phí bản quyền nếu chưa được phê duyệt.

Không hardcode 600 màn chơi.

Không sử dụng placeholder làm sản phẩm hoàn chỉnh.

Không báo cáo hoàn thành giả.

Không tự ý giảm số lượng puzzle type, chương hoặc màn chơi.

Nếu phát hiện lỗi kiến trúc, hiệu năng hoặc chất lượng mỹ thuật, ưu tiên xử lý nguyên nhân gốc.

Mọi module mới phải có khả năng nâng cấp độc lập, tái sử dụng và tương thích với hệ thống hiện tại.

Tiếp tục phát triển theo từng giai đoạn, cập nhật tiến độ, tài liệu kỹ thuật, changelog và kết quả kiểm thử sau mỗi đợt triển khai.

Mục tiêu cuối cùng: một game cổ tích giải đố 3D bằng giấy thủ công có 120 loại giải đố, 20 nhóm cơ chế, 12 chương, 600 màn chơi độc đáo, 60 đại giải đố, 3 kết thúc, đồ họa đúng ảnh tham chiếu, hiệu năng mobile tốt, không mất phí bản quyền engine và có kiến trúc dễ nâng cấp lâu dài.
