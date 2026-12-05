extends RefCounted
## 곁가지 의뢰와 게시판. 대사(★)는 원래 게임 그대로 옮겼다.
## 상태는 world.flags["q"][의뢰 id] = {"s": "on"|"done", "base": 받을 때까지 잡은 수, "got": [말 전한 사람]}
## 물건은 world.items[물건 id] = 개수, 돈은 world.gold.

const NAMES := {"ledger": "곡식 장부 (연명 민원서)", "coin9": "금화 한 닢", "kkongi": "작은 꽁꽁이", "mbottle": "미나리의 약병", "idback": "사원증",
	"jelly": "슬라임 젤리", "carrot": "갉아먹힌 당근", "honey": "벌꿀 단지", "ball": "빨간 공",
	"glasses": "할머니 돋보기", "kite": "빨간 방패연", "pot": "물약", "phone": "휴대폰",
	"herb": "약초 다발", "spore": "독 포자 주머니", "cap": "버럭버섯 갓", "collar": "바둑이 목걸이", "diary": "자물쇠 일기장", "hat": "밀짚모자",
	"cflower": "선인장 꽃", "sting": "전갈 독침", "compass": "할아버지의 나침반",
	"nose": "눈사람 당근 코", "feather": "펭귄 깃털", "crystal": "얼음 결정", "rod": "황금 낚싯대",
	"pearl": "꽃게 진주", "ember": "도깨비 불씨",
	"garlic": "알싸한 마늘", "tusk": "멧돼지 엄니", "sheet": "빈 양식", "ticket": "번호표", "lunch": "황 사장 도시락", "lid": "솥뚜껑",
	"parcel": "택배 상자", "pen": "볼펜",
	"reason": "사유서", "rstamp": "수입 인지", "receipt": "전출 신청 접수증", "files": "철수의 서류철 아홉 권", "flag": "응원 깃발", "liftkey": "승강기 열쇠",
	"wing": "번호표 날개", "dkey": "서랍 열쇠",
	"anyone": "소환 신청서 (아무나)", "mform": "뭉게의 신청서", "scrap": "좀먹은 종이"}
## 가방에서 마우스를 올리면 보이는 설명
const DESC := {"ledger": "엘름하임 곡식 장부 제1권. 반듯한 젊은 글씨.
뒷장은 연명 민원서. 전입 관리국 국장 귀하.",
	"coin9": "나나가 그 방에서 끝까지 쥐고 있던 금화.
돌려보내질 때도 안 놨다.",
	"kkongi": "설인 대장이 작게 다시 빚은 꽁꽁이.
갑옷 주인한테 보여 주라고 했다.",
	"mbottle": "가슴 답답한 데 먹는 약. 부작용은 하나, 먹으면 운다.
밥이 약이었으니 아직 안 먹었다.",
	"idback": "죽은 표정의 사진. 뒷면에 볼펜으로:
\"소속: 미정. 담당 업무: 맡은 것 전하기.\"",
	"pot": "마시면 체력이 돌아온다. C 키로도 마신다.", "jelly": "슬라임이 떨군 말랑한 젤리.\n여관 베개 속, 다리 반죽에 쓰인다.",
	"carrot": "들쥐가 갉아먹다 만 당근.\n농부 할머니 밭에서 없어진 것.", "honey": "꿀벌이 지키던 꿀 단지.\n상인이 사탕을 만든다.",
	"ball": "꼬마 동동이 잃어버린 빨간 공.", "glasses": "농부 할머니의 돋보기.", "kite": "꼬마 동동의 방패연.",
	"phone": "막차에서 졸 때 주머니에 있던 휴대폰.\n배터리 1%. 통신 없음. 누르면 꺼내 본다.",
	"herb": "그루터기 정령이 머리에 이고 다니던 약초.\n미나리 약초방의 재료.", "spore": "독버섯이 뿜는 포자를 담은 주머니.\n태우면 모기가 싹 사라진다나.",
	"cap": "버럭버섯의 화난 갓. 화날수록 국물이 진하다.", "collar": "멍멍 할아버지 손자가 사 준 바둑이 목걸이.",
	"diary": "여관 주인 언니의 일기장. 자물쇠가 잠겨 있다.\n읽으면 안 된다.", "hat": "멍멍 할아버지의 밀짚모자. 바둑이 이빨 자국이 있다.",
	"cflower": "따끔선인장 머리의 분홍 꽃. 차로 끓이면 향긋하다.", "sting": "모래전갈의 독침. 점괘가 따끔하게 맞는다나.",
	"compass": "오아시스를 처음 찾은 족장 할아버지의 나침반.\n바늘이 물을 가리킨다.",
	"nose": "삐진 눈사람의 당근 코. 아직 아삭하다.", "feather": "펭귄 도둑의 깃털. 이불을 만들면 폭신하다.",
	"crystal": "얼음 박쥐가 흘린 얼음 결정. 손에 쥐어도 녹지 않는다.", "rod": "얼음낚시 아저씨가 아버지께 물려받은 황금 낚싯대.",
	"pearl": "집게 꽃게가 품고 있던 진주. 가루로 렌즈를 닦으면 반짝인다.", "ember": "도깨비불이 남긴 불씨. 젖어도 꺼지지 않는다.",
	"garlic": "알싸 멧돼지가 갈기에 꽂고 다니던 마늘.
황 사장의 양념에 빠졌던 바로 그것.", "tusk": "알싸 멧돼지의 엄니. 마늘 냄새가 밴다.",
	"sheet": "서류 골렘이 흘린 빈 양식. 칸은 많은데 쓸 말이 없다.", "ticket": "대기소 번호표. \"40,113\".
제 차례가 사만 백십삼 번째라는 뜻.",
	"lunch": "황 사장이 기름종이로 싸 준 도시락. 마늘 양념이다.", "lid": "황 사장의 솥뚜껑. 기름 튀는 것도, 도장도 막는다.",
	"parcel": "택배 기사가 맡긴 작은 상자. 가볍다.
운송장 귀퉁이: \"인수: 40,113\".", "pen": "와이셔츠 가슴 주머니에 석 달째 꽂혀 있던 볼펜.
회사원의 유일한 무기.",
	"reason": "\"사유: 2번, 3번, 4번 창구가 서로를 요구하여 민원 진행 불가.\"", "rstamp": "수입 인지 한 장. 백 골드. 민원인 부담.",
	"receipt": "전출 신청. 신청인: 40,113. 접수 완료.
승인: (공란). 상태: 처리 중.", "files": "용사 자격 심사 내부용 사본 아홉 권.
아홉 번 모두 \"사유: 현지인\". 따질 때 쓰는 증빙.",
	"flag": "루루의 응원 깃발. 성에는 못 갖고 들어간다고 맡겼다.", "liftkey": "\"관리국 비품\"이라고만 새겨진 놋쇠 열쇠.
나나가 근위대장 허리에서 주웠다.",
	"wing": "번호표 나비의 날개. 찢어진 번호표다. 번호는 지워졌다.", "dkey": "서류함 미믹이 삼키고 있던 서랍 열쇠.",
	"anyone": "\"신청 내용: 용사 1명. 비고: 아무나.\"
배송 결과: 미성년. 수험생. 삼 년 전.", "mform": "공책을 찢은 종이. \"신청 내용: 친구 1명.\"
가슴 주머니, 볼펜 옆에 넣어 두었다.",
	"scrap": "좀벌레가 갉아 먹은 민원 서류 귀퉁이. 접수일만 남았다."}
const MON_NAMES := {"slime": "슬라임", "rat": "들쥐", "bee": "꿀벌", "poison": "독버섯", "roar": "버럭버섯", "treant": "그루터기 정령", "cactus": "따끔선인장", "scorp": "모래전갈",
	"snow": "삐진 눈사람", "penguin": "펭귄 도둑", "icebat": "얼음 박쥐",
	"lakeslime": "물방울 슬라임", "crab": "집게 꽃게", "wisp": "도깨비불", "boar": "알싸 멧돼지", "paper": "서류 골렘",
	"ticket": "번호표 나비", "mimic": "서류함 미믹", "silver": "좀벌레"}

## 몬스터가 떨구는 것: [물건, 확률], 돈 [최소, 최대]
const DROPS := {"slime": ["jelly", 0.45], "rat": ["carrot", 0.45], "bee": ["honey", 0.35],
	"poison": ["spore", 0.5], "roar": ["cap", 0.5], "treant": ["herb", 0.6], "cactus": ["cflower", 0.45], "scorp": ["sting", 0.45],
	"snow": ["nose", 0.4], "penguin": ["feather", 0.45], "icebat": ["crystal", 0.4],
	"lakeslime": ["jelly", 0.4], "crab": ["pearl", 0.4], "wisp": ["ember", 0.4], "boar": ["garlic", 0.6], "paper": ["sheet", 0.4],
	"ticket": ["wing", 0.45], "mimic": ["dkey", 0.4], "silver": ["scrap", 0.5]}
const GOLD := {"slime": [1, 2], "rat": [2, 3], "bee": [2, 3], "kingslime": [30, 30],
	"poison": [3, 4], "roar": [3, 5], "treant": [4, 6], "shroomking": [80, 80],
	"cactus": [5, 8], "scorp": [6, 9], "catboss": [150, 150], "turtle": [250, 250],
	"snow": [7, 10], "penguin": [6, 9], "icebat": [6, 9], "golem": [400, 400], "yeti": [500, 500],
	"lakeslime": [8, 12], "crab": [9, 13], "wisp": [9, 13], "octo": [600, 600], "fogking": [1000, 1000],
	"boar": [10, 14], "paper": [11, 15], "injoo": [1200, 1200],
	"ticket": [12, 16], "mimic": [14, 19], "staple": [1500, 1500], "silver": [1, 2]}

## 1장 떠나기 전에 꼭 해야 하는 곁가지(9-2에서 "전부 내가 처리한 건"으로 떠올리는 것들)
const REQUIRED := ["z0_jelly", "z0_glasses", "z0_kite", "z0_honey"]

## 주워야 하는 물건이 놓인 곳(구역, 자리). 그 의뢰를 받았을 때만 보인다.
const SPOTS := {"ball": ["west", Vector2(380, 352)], "glasses": ["west", Vector2(560, 880)], "kite": ["north", Vector2(1480, 404)],
	"collar": ["forest", Vector2(1660, 270)], "hat": ["forest", Vector2(1560, 790)], "diary": ["valley", Vector2(280, 250)], "compass": ["dunes", Vector2(300, 960)],
	"rod": ["penguinice", Vector2(1790, 915)]}

const LIST := [
	{"id": "z0_jelly", "giver": "여관 주인", "title": "말랑말랑 젤리 베개", "kind": "collect", "tgt": "jelly", "need": 6, "reward": {"gold": 20, "exp": 20, "pot": 2},
		"offer": ["손님들이 베개가 딱딱하대요. 그래서 생각했죠. 슬라임 젤리로 베개를 만들면?", "슬라임 젤리 6개만 구해 줄래요? 슬라임을 잡으면 가끔 떨어뜨려요."],
		"wait": "젤리는요? 지금 {c}/6개. 말랑할수록 좋아요!", "done": ["우와, 탱글탱글하네요! 첫 베개는 당신 거예요. …라고 하고 싶지만 물약으로 드릴게요."]},
	{"id": "z0_letter", "giver": "여관 주인", "req": ["z0_jelly"], "title": "여관 주인의 심부름", "kind": "talk", "tgt": ["뚝딱", "꼬마 동동", "촌장"], "need": 3, "reward": {"gold": 25, "exp": 35},
		"offer": ["젤리 베개 덕분에 손님이 늘었어요! 그래서 말인데… 부탁이 하나 더 있어요.", "목수 아저씨, 꼬마, 촌장님께 \"꿀잠 여관 젤리 베개 출시!\" 소식 좀 전해 줄래요?"],
		"talk": {"뚝딱": ["젤리 베개? 허리 아픈 데 좋겠구먼. 하나 맡아 두라고 전해 주게."], "꼬마 동동": ["베개 싸움 하기 딱 좋겠다! 엄마한테는 비밀이야."],
			"촌장": ["허허, 우리 마을에 명물이 생겼구먼. 촌장이 제일 먼저 써 봐야겠어."]},
		"wait": "소식은 전해 줬어요? {c}/3명.", "done": ["고마워요! 이제 온 마을이 꿀잠이에요."]},
	{"id": "z0_rats", "giver": "농부 할머니", "title": "들쥐 소탕 작전", "kind": "kill", "tgt": "rat", "need": 8, "reward": {"gold": 25, "exp": 30},
		"offer": ["요즘 들쥐 놈들이 내 당근밭을 거덜 내고 있어.", "북쪽 들판에 들쥐 소굴이 있다네. 8마리만 혼쭐을 내 주게!"],
		"wait": "들쥐는 어찌 됐나? {c}/8마리. 놈들 이빨 조심하게.", "done": ["아이고 시원하다! 우리 밭이 이제 좀 숨 쉬겠구먼."]},
	{"id": "z0_carrot", "giver": "농부 할머니", "req": ["z0_rats"], "title": "도둑맞은 당근", "kind": "collect", "tgt": "carrot", "need": 6, "reward": {"gold": 30, "exp": 30, "pot": 2},
		"offer": ["그런데 놈들이 훔쳐 간 당근이 아직 들판에 굴러다닌다네.", "갉아먹힌 거라도 괜찮아. 6개만 찾아다 주게. 들쥐들이 들고 다니거든."],
		"wait": "당근은? {c}/6개. 이빨 자국은 신경 쓰지 말게.", "done": ["이 정도면 당근 수프 한 솥은 끓이겠어. 고맙네, 젊은이."]},
	{"id": "z0_glasses", "giver": "농부 할머니", "req": ["z0_carrot"], "title": "할머니의 돋보기", "kind": "fetch", "tgt": "glasses", "need": 1, "reward": {"gold": 40, "exp": 60, "pot": 1},
		"offer": ["당근을 찾아 줘서 고맙구나. 그런데 이걸 어쩌나…", "당근 도둑을 쫓다가 돋보기를 떨어뜨렸단다. 서쪽 들판 연못가 풀밭 어딘가에.", "그게 없으면 바늘귀도 못 꿰어. 좀 찾아 주겠니?"],
		"wait": "돋보기는 서쪽 들판 연못가에 있을 게다. 반짝이는 걸 찾아보렴.", "done": ["아이고, 이제 다 보이는구나! 어머, 자네 얼굴이 이렇게 생겼었구나. 잘생겼네."]},
	{"id": "z0_ball", "giver": "꼬마 동동", "title": "날아간 빨간 공", "kind": "fetch", "tgt": "ball", "need": 1, "reward": {"gold": 15, "exp": 25},
		"offer": ["형! 내 공 좀 찾아 줘. 세게 찼더니 서문 밖 들판까지 날아갔어.", "엄마한테는 비밀이야. 엄마가 사 준 거거든."],
		"wait": "공 찾았어? 서쪽 들판 큰 나무 언덕 쪽이야!", "done": ["내 공이다! 형 최고! 이거 내가 그린 그림인데… 형 줄게. 아, 그냥 금화로 줄게."]},
	{"id": "z0_kite", "giver": "꼬마 동동", "req": ["z0_ball"], "title": "하늘로 날아간 방패연", "kind": "fetch", "tgt": "kite", "need": 1, "reward": {"gold": 35, "exp": 70},
		"offer": ["형! 이번엔 연이야. 줄이 끊어져서 꿀벌 언덕 너머 북쪽으로 날아갔어.", "거긴 꿀벌이 많아서 무서워서 못 가겠어… 형은 용사니까 괜찮지?"],
		"wait": "연은 꿀벌 언덕 너머, 북쪽 들판 위쪽에 있을 거야. 꿀벌 조심해!", "done": ["내 연이다! 형, 다음엔 같이 날리자. 아, 그리고 이거… 비상금이야."]},
	{"id": "z0_honey", "giver": "상인", "title": "꿀 사탕 대작전", "kind": "collect", "tgt": "honey", "need": 4, "reward": {"gold": 35, "exp": 30},
		"offer": ["손님, 돈 되는 이야기 하나 할까요? 꿀 사탕이 요즘 대유행이에요.", "북쪽 언덕 꿀벌들이 벌꿀 단지를 들고 다녀요. 4개만 구해 오시면 후하게 쳐 드리죠!"],
		"wait": "꿀은요? {c}/4개. 벌에 쏘이면 그건 손님 부담이에요.", "done": ["달콤하네요! 사탕 팔리면 손님 덕인 줄 알게요. 수익 배분은… 이걸로 퉁 치시죠."]},
	{"id": "z0_bees", "giver": "촌장", "title": "꿀벌 경보", "kind": "kill", "tgt": "bee", "need": 10, "reward": {"gold": 30, "exp": 40},
		"offer": ["요즘 꿀벌들이 마을까지 내려와서 빨래를 쏜다네. 빨래를! 왜 빨래를!", "북쪽 꿀벌 언덕에서 10마리만 쫓아 주게.", "꿀벌은 날아다녀서 칼이 잘 안 맞는다네. 봉구의 화살로 떨어뜨리게."],
		"wait": "꿀벌은 좀 줄었나? {c}/10마리. 빨래가 걱정일세.", "done": ["이제 빨래를 널 수 있겠군! 자네는 마을의 빨래 수호자일세."]},
	{"id": "z0_slime", "giver": "촌장", "req": ["z0_bees"], "title": "말랑말랑 대청소", "kind": "kill", "tgt": "slime", "need": 20, "reward": {"gold": 40, "exp": 60},
		"offer": ["꿀벌 경보는 해제됐네. 이제 남은 건… 마을 앞을 뒤덮은 슬라임들이야.", "아침마다 문을 열면 슬라임이 \"말랑\" 하고 인사를 해. 스무 마리만 정리해 주게."],
		"wait": "슬라임 {c}/20마리. 말랑말랑한 건 베개로만 충분하네.", "done": ["마을 앞이 훤해졌군! 오늘 아침엔 문을 활짝 열 수 있겠어."]},
	{"id": "z0_glue", "giver": "뚝딱", "after_step": "boss", "title": "다리 기둥 젤리 반죽", "kind": "collect", "tgt": "jelly", "need": 10, "reward": {"gold": 45, "exp": 70, "pot": 1},
		"offer": ["왕슬라임 젤리는 접착제고, 다리 기둥 틈은 보통 젤리로 메워야 해.", "슬라임 젤리 10개만 더 모아 주게. 기둥이 튼튼해야 자네도 안심하고 건너지."],
		"wait": "젤리 {c}/10개. 기둥 틈이 아직 숭숭 뚫려 있네.", "done": ["딱 좋아! 이제 왕슬라임 젤리만 있으면 세상에서 제일 말랑하고 튼튼한 다리가 될 걸세."]},
	# ── 2장 모렐 마을(원래 게임의 곁가지 그대로. 골짜기 방향만 이 판의 지도에 맞춰 "남쪽"으로 고침) ──
	{"id": "z1_caps", "giver": "요리사 국자", "after_step": "c2_hunt", "title": "축제 전골 재료", "kind": "collect", "tgt": "cap", "need": 8, "reward": {"gold": 45, "exp": 40, "pot": 2},
		"offer": ["범인을 잡든 못 잡든, 음식은 다시 만들어야 해요!", "버럭버섯 갓 8개만 구해 주세요. 화난 버섯일수록 국물이 진해요.", "버럭버섯이 고함을 지르면 다들 겁먹어서 힘이 빠져요. 응원해 줄 사람이 있으면 좋을 텐데…"],
		"wait": "버섯 갓은요? {c}/8개. 국물이 기다려요.", "done": ["이 향! 이 탄력! 축제 전골은 살았어요. 흑흑, 감동이에요."]},
	{"id": "z1_spore", "giver": "여관 주인 언니", "after_step": "c2_hunt", "title": "독 포자 모기향", "kind": "collect", "tgt": "spore", "need": 5, "reward": {"gold": 40, "exp": 40},
		"offer": ["숲이라 모기가 너무 많아요. 그런데 독버섯 포자를 태우면 모기가 싹 사라진대요.", "독 포자 주머니 5개만 구해 줄래요? 독버섯한테 맞으면 독이 오르니 조심하고요."],
		"wait": "포자는요? {c}/5개. 남쪽 독버섯 골짜기에 많아요.", "done": ["이제 손님들이 모기 대신 저를 칭찬하겠네요! 고마워요."]},
	{"id": "z1_dog", "giver": "멍멍 할아버지", "after_step": "c2_hunt", "title": "바둑이의 목걸이", "kind": "fetch", "tgt": "collar", "need": 1, "reward": {"gold": 35, "exp": 50},
		"offer": ["바둑이가 그날 밤 짖다가 숲으로 뛰어갔다네. 목줄만 남기고.", "방금 바둑이는 돌아왔는데, 목걸이를 북동쪽 숲 끝에 떨어뜨리고 왔지 뭔가.", "그거라도 찾아 주겠나? 손자가 사 준 거라서…"],
		"wait": "목걸이는 북동쪽 숲 끝 어딘가에 있을 걸세.", "done": ["이거야, 이거! 바둑이야, 다시는 잃어버리지 말거라. 고맙네, 젊은이."]},
	{"id": "z1_treant", "giver": "이장 버섯수염", "after_step": "c2_hunt", "title": "길 막는 그루터기", "kind": "kill", "tgt": "treant", "need": 8, "reward": {"gold": 50, "exp": 60},
		"offer": ["그루터기 정령들이 숲길에 뿌리를 내려서 짐수레가 못 다닌다네.", "8마리만 쫓아 주게. 껍질이 단단해서 힘센 전사가 있어야 벗겨질 걸세."],
		"wait": "그루터기는? {c}/8마리.", "done": ["숲길이 뻥 뚫렸군! 짐수레 아저씨가 고맙다고 전해 달라네."]},
	{"id": "z1_herb2", "giver": "요리사 국자", "after_step": "c2_hunt", "req": ["z1_caps"], "title": "향긋한 약초 양념", "kind": "collect", "tgt": "herb", "need": 8, "reward": {"gold": 50, "exp": 70, "pot": 2},
		"offer": ["버섯 전골은 완성! 그런데 뭔가 2% 부족해.", "약초를 다져 넣으면 향이 확 살아나거든. 약초 다발 8개만 구해 줘!"],
		"wait": "약초 {c}/8개. 전골이 보글보글 기다리는 중이야.", "done": ["음~ 이 향기! 이번 축제 전골은 전설이 될 거야. 한 그릇 먹고 가!"]},
	{"id": "z1_diary", "giver": "여관 주인 언니", "after_step": "c2_hunt", "req": ["z1_spore"], "title": "자물쇠 일기장", "kind": "fetch", "tgt": "diary", "need": 1, "reward": {"gold": 45, "exp": 70},
		"offer": ["저기… 부끄러운 부탁인데요.", "산책하다가 일기장을 잃어버렸어요. 남쪽 골짜기 북서쪽 구석이었던 것 같아요.", "자물쇠가 있으니까 읽지는 못할 거예요. …읽으면 안 돼요!"],
		"wait": "일기장은 남쪽 골짜기 북서쪽 구석에 있을 거예요. 절대 열어 보면 안 돼요!", "done": ["찾았다! …자물쇠 그대로죠? 다행이다. 고마워요, 정말로."]},
	{"id": "z1_poison", "giver": "이장 버섯수염", "after_step": "c2_hunt", "req": ["z1_treant"], "title": "독버섯 골짜기 정화", "kind": "kill", "tgt": "poison", "need": 12, "reward": {"gold": 55, "exp": 80},
		"offer": ["그루터기는 치웠는데, 남쪽 골짜기 독버섯들이 포자를 뿜어서 축제 장식이 다 시들어.", "독버섯 12마리만 혼내 주게. 독이 묻으면 약초방 아가씨한테 해독을 부탁하고."],
		"wait": "독버섯 {c}/12마리. 콜록, 포자가 여기까지 날아오네.", "done": ["공기가 맑아졌어! 이제 축제 장식을 다시 달 수 있겠구먼."]},
	{"id": "z1_hat", "giver": "멍멍 할아버지", "after_step": "c2_hunt", "req": ["z1_dog"], "title": "바람에 날아간 밀짚모자", "kind": "fetch", "tgt": "hat", "need": 1, "reward": {"gold": 50, "exp": 80, "pot": 1},
		"offer": ["목걸이 고맙네. 그런데 바둑이 녀석이 이번엔 내 밀짚모자를 물고 뛰어갔어.", "남동쪽 그루터기 숲 끝까지 갔다더군. 그 모자 없으면 머리가 시려서…"],
		"wait": "밀짚모자는 남동쪽 숲 끝일세. 그루터기들이 사나우니 조심하게.", "done": ["이거야! 바둑이 이빨 자국이 났지만… 이것도 추억이지. 허허."]},
	# ── 3장 오아시스(원래 게임의 곁가지 그대로. 3-3 수사와 겹치는 z2_hello, 본편이 된 z2_dun은 뺐음) ──
	{"id": "z2_scorp", "giver": "낙타 터벅이", "after_step": "c3_ruin", "title": "전갈 때문에 못 쉬어", "kind": "kill", "tgt": "scorp", "need": 10, "reward": {"gold": 70, "exp": 100},
		"offer": ["…우물우물. 북쪽 바위 골짜기가 내 낮잠 자리였는데 모래전갈들이 차지했어.", "10마리만 쫓아 줘. 걔네 껍데기는 엄청 단단해. 힘센 전사가 벗겨 줘야 해.", "그리고 독침에 찔리면 따끔해. 약초꾼이 있으면 좋겠지. 나는 낙타라 괜찮아."],
		"wait": "모래전갈 {c}/10마리. …우물우물.", "done": ["…우물. 고마워. 이제 낮잠 잘 수 있겠다. 이건 등의 혹에 모아 둔 금화야. 물도 좀 있었는데 내가 마셨어."]},
	{"id": "z2_sting", "giver": "모래점 할멈", "after_step": "c3_ruin", "title": "점괘에 쓸 독침", "kind": "collect", "tgt": "sting", "need": 6, "reward": {"gold": 70, "exp": 90, "pot": 2},
		"offer": ["점을 더 정확히 보려면 전갈 독침이 필요하단다.", "6개만 구해 오렴. 왜 독침이냐고? 따끔한 점괘가 잘 맞거든."],
		"wait": "독침은? {c}/6개. 전갈한테서 얻을 수 있단다.", "done": ["좋아, 좋아. 점괘가 또렷하구나… 너는 곧 아주 커다란 거북이를 만나겠구나.", "이건 복채 대신이야. 물약 두 병 넣어 줬다."]},
	{"id": "z2_flower", "giver": "천막 여관 주인", "after_step": "c3_ruin", "title": "선인장 꽃 차", "kind": "collect", "tgt": "cflower", "need": 6, "reward": {"gold": 70, "exp": 90},
		"offer": ["물이 귀해서 손님들한테 선인장 꽃 차를 드리려고 해요.", "따끔선인장한테서 꽃을 6송이만 구해 주세요. 걔들, 땅속에 숨어 있어서 찾기 힘들어요."],
		"wait": "선인장 꽃 {c}/6송이. 땅속에 숨은 녀석들을 잘 찾아보세요.", "done": ["향긋해요! 이제 손님들 냄새… 아니, 기분이 좋아지겠어요."]},
	{"id": "z2_cactus", "giver": "낙타 터벅이", "after_step": "c3_ruin", "req": ["z2_scorp"], "title": "낙타 간식 사냥", "kind": "kill", "tgt": "cactus", "need": 15, "reward": {"gold": 90, "exp": 140},
		"offer": ["전갈이 없으니 이제 배가 고프네. 낙타는 선인장을 좋아하거든.", "걸어 다니는 선인장 15마리만 잡아 줘. 가시는 내가 알아서 뱉을게."],
		"wait": "선인장 {c}/15마리. 꼬르륵.", "done": ["냠냠… 따가워도 맛있어! 고마워, 이건 내가 모은 금화야. 어디서 났는지는 묻지 마."]},
	{"id": "z2_compass", "giver": "족장 꼬불수염", "after_step": "c3_ruin", "title": "할아버지의 나침반", "kind": "fetch", "tgt": "compass", "need": 1, "reward": {"gold": 100, "exp": 160, "pot": 2},
		"offer": ["오아시스를 처음 찾은 내 할아버지의 나침반이 있었지.", "모래 폭풍 때 남서쪽 모래 언덕 끝에 묻혀 버렸어. 그걸 찾으면 물길을 다시 읽을 수 있을 텐데."],
		"wait": "나침반은 서쪽 모래 언덕 남쪽 끝에 묻혀 있을 걸세.", "done": ["이 나침반이야! 바늘이 아직도 물을 가리키는군. 고맙네, 젊은이."]},
	# ── 4장 테르멘(원래 게임의 곁가지 그대로. 4-3 수사와 겹치는 z3_hello, 본편이 된 z3_dun·z3_dolsoe·z3_boss는 뺐음) ──
	{"id": "z3_penguin", "giver": "얼음낚시 아저씨", "after_step": "c4_cave", "title": "물고기 도둑 소탕", "kind": "kill", "tgt": "penguin", "need": 10, "reward": {"gold": 90, "exp": 140},
		"offer": ["남쪽 빙판의 펭귄 도둑들이 내 물고기를 몽땅 훔쳐 가. 10마리만 혼내 줘.", "조심해. 걔네는 부딪히면 금화를 훔쳐서 도망가. 도둑 잡는 데는 도둑이 최고라던데…"],
		"wait": "펭귄 도둑 {c}/10마리. 내 물고기 돌려줘!", "done": ["오! 오늘 처음으로 물고기가 걸렸어! 고마워, 이건 그동안 모아 둔 낚시 상금이야."]},
	{"id": "z3_bat", "giver": "얼음낚시 아저씨", "after_step": "c4_cave", "req": ["z3_penguin"], "title": "얼음 박쥐 쫓기", "kind": "kill", "tgt": "icebat", "need": 10, "reward": {"gold": 90, "exp": 150},
		"offer": ["이번엔 얼음 박쥐야. 북동쪽 언덕에서 내 낚싯줄을 물어뜯어.", "걔네는 날아다녀서 칼로는 잘 안 맞아. 활 잘 쏘는 친구 있어?"],
		"wait": "얼음 박쥐 {c}/10마리. 낚싯줄이 남아나질 않아.", "done": ["이제 낚싯줄 걱정 끝! 다음은… 물고기가 걸리는 것만 남았군. 이십 년째지만."]},
	{"id": "z3_rod", "giver": "얼음낚시 아저씨", "after_step": "c4_cave", "req": ["z3_bat"], "title": "황금 낚싯대", "kind": "fetch", "tgt": "rod", "need": 1, "reward": {"gold": 120, "exp": 200, "pot": 2},
		"offer": ["박쥐들 덕에 놀라서 낚싯대를 던져 버렸지 뭔가. 그것도 아버지가 물려준 황금 낚싯대를.", "남동쪽 빙판 끝으로 미끄러져 갔어. 펭귄들이 가지고 놀기 전에 찾아 주게."],
		"wait": "낚싯대는 남쪽 빙판의 남동쪽 끝일세. 미끄러우니 조심하고.", "done": ["이게 있어야 큰 놈을 낚지! 이 낚싯대로 잡은 물고기 이야기는 다음에 해 주지. 세 시간쯤 걸려."]},
	{"id": "z3_feather", "giver": "온천마을 상인", "after_step": "c4_cave", "title": "깃털 이불 대작전", "kind": "collect", "tgt": "feather", "need": 6, "reward": {"gold": 90, "exp": 130},
		"offer": ["펭귄 깃털로 이불을 만들면 엄청 팔릴 거예요! 6개만 구해 주세요.", "팔리면 손님 덕이고, 안 팔리면… 제가 덮고 자죠, 뭐."],
		"wait": "펭귄 깃털 {c}/6개. 펭귄 도둑들한테서 얻을 수 있어요.", "done": ["폭신폭신! 첫 이불은 제가 덮을게요. 시험용이에요, 시험용."]},
	{"id": "z3_nose", "giver": "꼬마 눈송이", "after_step": "c4_cave", "title": "세상에서 제일 큰 눈사람", "kind": "collect", "tgt": "nose", "need": 6, "reward": {"gold": 80, "exp": 130},
		"offer": ["나 세상에서 제일 큰 눈사람 만들 거야! 근데 코가 없어.", "삐진 눈사람들이 당근 코를 갖고 있어. 6개만 구해 줘! 걔네는 눈덩이를 던지니까 방패 있는 사람이랑 가!"],
		"wait": "당근 코 {c}/6개! 눈사람 얼굴이 아직 밋밋해.", "done": ["우와, 코가 여섯 개 달린 눈사람이야! …이상한가? 아니야, 멋있어!"]},
	{"id": "z3_snow", "giver": "꼬마 눈송이", "after_step": "c4_cave", "req": ["z3_nose"], "title": "눈싸움 대결", "kind": "kill", "tgt": "snow", "need": 15, "reward": {"gold": 100, "exp": 170},
		"offer": ["눈사람 완성! 그런데 눈사람 몬스터들이 우리 눈사람한테 눈을 던져!", "눈싸움 대결이야. 15마리 이기면 우리가 챔피언!"],
		"wait": "눈사람 몬스터 {c}/15. 우리 눈사람이 녹기 전에!", "done": ["이겼다! 우리가 테르멘 눈싸움 챔피언이야! 상금은 내 저금통에서 줄게."]},
	{"id": "z3_towel", "giver": "온천 할멈", "after_step": "c4_cave", "title": "온천 수건 말리기", "kind": "collect", "tgt": "feather", "need": 8, "reward": {"gold": 110, "exp": 180},
		"offer": ["온천이 식으니 수건도 안 마르네.", "펭귄 깃털로 수건을 털면 금방 뽀송해진다던데, 8개만 구해 주겠나?"],
		"wait": "깃털 {c}/8개. 수건이 축축해.", "done": ["뽀송뽀송! 온천이 다시 따뜻해지면 손님한테 제일 먼저 내주겠네."]},
	# ── 5장 네벨 나루터(원래 게임의 곁가지 그대로. 5-1 수사와 겹치는 z4_hello, 본편이 된 z4_relic·z4_dun·z4_boss·z4_kku는 뺐음) ──
	{"id": "z4_crab", "giver": "개구리 우체부", "after_step": "c5_temple", "title": "편지를 찢는 꽃게", "kind": "kill", "tgt": "crab", "need": 10, "reward": {"gold": 150, "exp": 260},
		"offer": ["개굴… 북쪽 모래톱 꽃게들이 제 편지 가방을 집게로 싹둑싹둑 해요.", "10마리만 혼내 주세요! 껍데기가 엄청 단단하니까 힘센 전사랑 가요!"],
		"wait": "집게 꽃게 {c}/10마리. 개굴, 편지가 쌓여만 가요.", "done": ["개굴개굴! 이제 편지를 마음껏 배달할 수 있어요! 이건 배달 수당이에요."]},
	{"id": "z4_pearl", "giver": "등대지기 할멈", "after_step": "c5_temple", "title": "등대 렌즈 닦기", "kind": "collect", "tgt": "pearl", "need": 5, "reward": {"gold": 150, "exp": 240, "pot": 3},
		"offer": ["등대 렌즈가 뿌예서 안개 속에선 빛이 안 닿아.", "꽃게 진주 가루로 닦으면 반짝반짝해진다던데, 5개만 구해 줄래?"],
		"wait": "진주는? {c}/5개. 꽃게들이 가끔 품고 있어.", "done": ["반짝반짝! 이제 등대 불이 안개를 조금은 뚫겠어. 물약도 몇 병 챙겨 가."]},
	{"id": "z4_wisp", "giver": "등대지기 할멈", "after_step": "c5_temple", "req": ["z4_pearl"], "title": "도깨비불 장난", "kind": "kill", "tgt": "wisp", "need": 10, "reward": {"gold": 160, "exp": 280},
		"offer": ["남쪽 늪 도깨비불들이 등대 불인 척하면서 배를 헷갈리게 해.", "걔네는 둥둥 떠다니고 \"왁!\" 하고 놀래켜서 겁먹게 해. 활 잘 쏘는 애랑 응원 잘하는 애를 데려가."],
		"wait": "도깨비불 {c}/10마리. 놀라도 넘어지진 말고.", "done": ["이제 등대 불이 진짜 등대 불이야! 고마워, 젊은이."]},
	{"id": "z4_ember", "giver": "나루터 여관 주인", "after_step": "c5_temple", "title": "꺼지지 않는 불씨", "kind": "collect", "tgt": "ember", "need": 6, "reward": {"gold": 150, "exp": 250},
		"offer": ["안개 때문에 장작이 다 눅눅해서 불이 안 붙어요.", "도깨비불 불씨는 젖어도 안 꺼진대요! 6개만 모아 주세요. 따뜻한 국을 끓여 드릴게요."],
		"wait": "불씨 {c}/6개. 국이 식어 가요.", "done": ["보글보글! 오랜만에 따뜻한 국이에요. 손님 덕분이에요."]},
	{"id": "z4_slime", "giver": "뱃사공 노젓개", "after_step": "c5_temple", "title": "물방울 슬라임 퇴치", "kind": "kill", "tgt": "lakeslime", "need": 12, "reward": {"gold": 160, "exp": 280},
		"offer": ["나루터에 물방울 슬라임이 너무 많아. 때리면 갈라져서 끝이 없어!", "불로 증발시키면 안 갈라진다던데… 그 잠꾸러기 마법사가 불을 잘 쓴다더군."],
		"wait": "물방울 슬라임 {c}/12마리. 갈라진 것도 세는 거야!", "done": ["나루터가 깨끗해졌군! 이제 안개만 걷히면 배를 띄울 수 있어."]},
	# ── 6장 기다림 마을 ──
	{"id": "z5_boar", "giver": "앞치마 두른 노인", "after_step": "c6_town", "title": "텃밭 지키기", "kind": "kill", "tgt": "boar", "need": 10, "reward": {"gold": 180, "exp": 320},
		"offer": ["번호가 불리면 뭘 할지는 까먹었는데, 텃밭은 안 까먹었어.", "남쪽 풀밭 멧돼지들이 자꾸 내려와서 배추를 파헤쳐. 열 마리만 쫓아 주게."],
		"wait": "멧돼지 {c}/10마리. 배추가 남아날지 모르겠네.", "done": ["허허, 배추가 무사하네. 다음 김장은 자네 몫도 담가 두지."]},
	{"id": "z5_sheet", "giver": "넥타이 맨 남자", "after_step": "c6_highway", "title": "다시 쓰는 이력서", "kind": "collect", "tgt": "sheet", "need": 6, "reward": {"gold": 190, "exp": 330, "pot": 2},
		"offer": ["가도의 서류 골렘들이 빈 양식을 흘리고 다닌다면서요.", "여섯 장만 주워 주세요. 이력서를 다시 써 보려고요. 경력란에… 대기 이십 년이라고 쓰면 되려나."],
		"wait": "빈 양식 {c}/6장. 볼펜은 있으니까요.", "done": ["…다 썼어요. 보낼 데는 없지만, 쓰고 나니 좀 낫네요."]},
	{"id": "z5_paper", "giver": "구 반장", "after_step": "c6_highway", "title": "가도 정리", "kind": "kill", "tgt": "paper", "need": 8, "reward": {"gold": 200, "exp": 350},
		"offer": ["반장으로서 하나 부탁하지. 가도의 종이 뭉치들이 장 보러 가는 사람을 막아 세운다네.", "여덟만 고쳐 써 주게. 묻지는 않겠네. 어떻게 하는지는."],
		"wait": "서류 골렘 {c}/8. 쓰러뜨린 다음 F를 꾹, 이라더군.", "done": ["가도가 조용해졌군. …줄 밖에도 할 일이 있었구먼."]},
	# ── 7장 왕도 ──
	{"id": "z6_wing", "giver": "빵집 주인", "after_step": "c7_hall", "title": "번호표 상자 고치기", "kind": "collect", "tgt": "wing", "need": 6, "reward": {"gold": 220, "exp": 380, "pot": 2},
		"offer": ["관리국 안 나비들 봤어요? 날개가 전부 번호표예요. 우리 가게 상자에서 날아간 것도 있을걸요.", "여섯 장만 주워다 주세요. 상자에 도로 넣으려고요. …번호는 지워졌어도 종이는 종이니까."],
		"wait": "번호표 날개 {c}/6장. 빵은 식어도 번호표는 안 식어요.", "done": ["고마워요! 이건 덤이에요. 번호표 없이 드리는 빵이에요. 쉿."]},
	{"id": "z6_ticket", "giver": "번호표 할아버지", "after_step": "c7_hall", "title": "2번의 부탁", "kind": "kill", "tgt": "ticket", "need": 12, "reward": {"gold": 240, "exp": 400},
		"offer": ["민원동에 번호표 나비가 들끓는다지. 그놈들이 날아다니면 호명 소리가 안 들려.", "열두 마리만 잡아 주게. 1번이 불리면… 다음은 내 차례니까. 들어야 해."],
		"wait": "번호표 나비 {c}/12. 호명 소리, 들리던가?", "done": ["조용해졌군. …여전히 1번이야. 그래도 들을 수는 있겠지."]},
	{"id": "z6_mimic", "giver": "공원 아가씨", "after_step": "c7_hall", "title": "서랍 속 연애편지", "kind": "kill", "tgt": "mimic", "need": 6, "reward": {"gold": 230, "exp": 390},
		"offer": ["혼인 신고서를 냈는데 서류함이 꿀꺽 삼켰대요. 민원동 서류함 중에 살아 있는 게 있다나 봐요.", "여섯 개만 혼내 주세요. 숨어 있으면 고양이 귀 달린 친구가 잘 찾는다던데요?"],
		"wait": "서류함 미믹 {c}/6. 서류함인 척하는 서류함이래요.", "done": ["찾았대요, 제 신고서! 접수는… 됐대요. 승인은 처리 중이래요. …그래도 기뻐요."]},
]

const STORY := preload("res://world/story.gd")


static func q(w: Node) -> Dictionary:
	if not w.flags.has("q"):
		w.flags["q"] = {}
	return w.flags["q"]


static func find(id: String) -> Dictionary:
	for d: Dictionary in LIST:
		if d["id"] == id:
			return d
	return {}


static func state(w: Node, id: String) -> String:
	return q(w).get(id, {}).get("s", "")


## 받을 수 있는가: 이야기가 인사를 마친 뒤, 앞 의뢰를 끝냈을 때
static func available(w: Node, d: Dictionary) -> bool:
	if state(w, d["id"]) != "":
		return false
	if not STORY.at_least(w, d.get("after_step", "chulsu")):
		return false
	for r: String in d.get("req", []):
		if state(w, r) != "done":
			return false
	return true


static func progress(w: Node, d: Dictionary) -> int:
	var st: Dictionary = q(w).get(d["id"], {})
	match d["kind"]:
		"kill": return int(w.kills.get(d["tgt"], 0)) - int(st.get("base", 0))
		"collect", "fetch": return int(w.items.get(d["tgt"], 0))
		"talk": return st.get("got", []).size()
	return 0


static func complete(w: Node, d: Dictionary) -> bool:
	return progress(w, d) >= int(d["need"])


static func _say(who: String, texts: Array) -> Array:
	var out: Array = []
	for t: String in texts:
		out.append({"t": "say", "who": who, "text": t})
	return out


## 이 사람에게 말을 걸었을 때 곁가지 의뢰 쪽에서 할 말. 없으면 빈 사전. {lines, then}
static func talk(w: Node, who: String) -> Dictionary:
	# 1) 끝낼 수 있는 의뢰
	for d: Dictionary in LIST:
		if d["giver"] == who and state(w, d["id"]) == "on" and complete(w, d):
			return {"lines": _say(who, d["done"]) + [{"t": "say", "who": "", "text": "의뢰 완료: " + d["title"]}],
				"then": func() -> void: finish(w, d)}
	# 2) 말 전하기 의뢰의 상대
	for d: Dictionary in LIST:
		if d["kind"] == "talk" and state(w, d["id"]) == "on" and d["talk"].has(who):
			var got: Array = q(w)[d["id"]].get("got", [])
			if not who in got:
				return {"lines": _say(who, d["talk"][who]), "then": func() -> void:
					got.append(who)
					q(w)[d["id"]]["got"] = got}
	# 3) 새 의뢰
	for d: Dictionary in LIST:
		if d["giver"] == who and available(w, d):
			return {"lines": _say(who, d["offer"]) + [{"t": "say", "who": "", "text": "의뢰를 받았다: " + d["title"]}],
				"then": func() -> void: accept(w, d)}
	# 4) 진행 중인 의뢰
	for d: Dictionary in LIST:
		if d["giver"] == who and state(w, d["id"]) == "on":
			return {"lines": _say(who, [String(d["wait"]).replace("{c}", str(min(progress(w, d), int(d["need"]))))])}
	return {}


static func accept(w: Node, d: Dictionary) -> void:
	q(w)[d["id"]] = {"s": "on", "base": int(w.kills.get(d.get("tgt", ""), 0)) if d["kind"] == "kill" else 0, "got": []}
	w.refresh_pickups()
	w._save()


static func finish(w: Node, d: Dictionary) -> void:
	if d["kind"] in ["collect", "fetch"]:
		w.items[d["tgt"]] = int(w.items.get(d["tgt"], 0)) - int(d["need"])
	q(w)[d["id"]]["s"] = "done"
	give(w, d["reward"])
	w._save()


static func give(w: Node, r: Dictionary) -> void:
	if r.has("gold"):
		w.gold += int(r["gold"])
	if r.has("pot"):
		w.items["pot"] = int(w.items.get("pot", 0)) + int(r["pot"])
	if r.has("exp"):
		w.gain_exp(int(r["exp"]))
	var parts: Array = []
	if r.has("gold"): parts.append("%d골드" % int(r["gold"]))
	if r.has("pot"): parts.append("물약 %d" % int(r["pot"]))
	if r.has("exp"): parts.append("경험치 %d" % int(r["exp"]))
	w._float_text("+" + " · ".join(parts), w.player.global_position + Vector2(-50, -96), Color(1, 0.9, 0.5))


## 머리 위 표시: "?" 끝낼 수 있음, "!" 새 의뢰, "…" 말 전할 상대
static func mark(w: Node, who: String) -> String:
	for d: Dictionary in LIST:
		if d["giver"] == who and state(w, d["id"]) == "on" and complete(w, d):
			return "?"
	for d: Dictionary in LIST:
		if d["kind"] == "talk" and state(w, d["id"]) == "on" and d["talk"].has(who) and not who in q(w)[d["id"]].get("got", []):
			return "…"
	for d: Dictionary in LIST:
		if d["giver"] == who and available(w, d):
			return "!"
	return ""


## 화면 오른쪽 위에 보일 진행 중인 곁가지: ["젤리 베개 3/6", ...]
static func active_lines(w: Node) -> Array:
	var out: Array = []
	for d: Dictionary in LIST:
		if state(w, d["id"]) == "on":
			var c: int = min(progress(w, d), int(d["need"]))
			var done := c >= int(d["need"])
			out.append({"id": d["id"], "text": "%s  %d/%d" % [d["title"], c, int(d["need"])] if d["kind"] != "fetch" else d["title"] + ("  (찾음)" if done else ""),
				"done": done, "who": d["giver"], "item": d["tgt"] if d["kind"] in ["collect", "fetch", "kill"] else "",
				"detail": detail(d, c, done)})
	return out


## 마우스를 올리면 뜨는 상세 창 내용: 제목·맡긴 사람·사연·진행·보상
static func detail(d: Dictionary, c: int, done: bool) -> Dictionary:
	var need := int(d["need"])
	var prog := ""
	match String(d["kind"]):
		"kill": prog = "쓰러뜨림 %d / %d" % [c, need]
		"collect": prog = "%s 모으기 %d / %d" % [NAMES.get(d["tgt"], "물건"), c, need]
		"fetch": prog = "%s: %s" % [NAMES.get(d["tgt"], "물건"), "찾음" if done else "아직 못 찾음"]
		"talk":
			prog = "전함 %d / %d" % [c, need]
			if d["tgt"] is Array:
				prog += "  (%s)" % ", ".join(d["tgt"])
	if done:
		prog += "  →  %s에게 돌아가 알리자" % d["giver"]
	var rw: Dictionary = d.get("reward", {})
	var parts: Array = []
	if rw.has("gold"):
		parts.append("돈 %d" % int(rw["gold"]))
	if rw.has("exp"):
		parts.append("경험 %d" % int(rw["exp"]))
	if rw.has("pot"):
		parts.append("물약 %d" % int(rw["pot"]))
	return {"title": d["title"], "giver": d["giver"], "story": " ".join(d.get("offer", [])),
		"prog": prog, "reward": " · ".join(parts), "done": done}


## 할 일에 적는 한 줄: 아직 안 받았으면 누구에게 듣기, 받았으면 개수
static func short_line(w: Node, d: Dictionary) -> String:
	if state(w, d["id"]) == "":
		return "%s의 부탁 듣기" % d["giver"]
	var c: int = min(progress(w, d), int(d["need"]))
	if c >= int(d["need"]):
		return "%s  →  %s에게" % [d["title"], d["giver"]]
	if d["kind"] == "fetch":
		return "%s  (아직 못 찾음)" % d["title"]
	return "%s  %d/%d" % [d["title"], c, int(d["need"])]


## 길 안내가 갈 곳: {"area": [구역…], "who": [사람…], "pos": 자리(spot_area 안)}
static func goal_of(w: Node, id: String) -> Dictionary:
	var d := find(id)
	if d.is_empty():
		return {}
	var who: Array = []
	var areas: Array = []
	if state(w, id) == "" or complete(w, d):
		who = [d["giver"]]
	elif d["kind"] == "talk":
		var got: Array = q(w).get(id, {}).get("got", [])
		for t: String in d["tgt"]:
			if not t in got:
				who.append(t)
	elif d["kind"] == "fetch" and SPOTS.has(d["tgt"]):
		return {"area": [SPOTS[d["tgt"]][0]], "pos": SPOTS[d["tgt"]][1], "spot_area": SPOTS[d["tgt"]][0]}
	else:
		var kinds: Array = [String(d["tgt"])]
		if d["kind"] == "collect":          # 그 물건을 떨구는 몬스터들
			kinds = []
			for m: String in DROPS:
				if DROPS[m][0] == d["tgt"]:
					kinds.append(m)
		for aid: String in w._areas:
			for m: Dictionary in w._areas[aid].get("monsters", []):
				if m.get("kind", "") in kinds and not aid in areas:
					areas.append(aid)
	for aid: String in w._areas:
		for n: Dictionary in w._areas[aid].get("npcs", []):
			if n["who"] in who and not aid in areas:
				areas.append(aid)
	return {"area": areas, "who": who}


static func required_left(w: Node) -> Array:
	var out: Array = []
	for id: String in REQUIRED:
		if state(w, id) != "done":
			out.append(find(id))
	return out


# ------------------------------------------------------------------ 게시판
const REP := [[0, "낯선 사람"], [5, "단골손님"], [10, "이웃사촌"], [20, "마을 영웅"]]

## 마을마다 게시판: 저장 이름, 명성 이름, 의뢰에 나오는 몬스터, 게시판 앞 자리. 명성은 마을마다 따로 쌓인다
const BOARDS := {
	"town": {"key": "board", "rep": "rep", "name": "엘름하임 게시판", "mons": ["slime", "rat", "bee"], "at": Vector2(1042, 588)},
	"oasis": {"key": "board_oasis", "rep": "rep_oasis", "name": "오아시스 게시판", "mons": ["cactus", "scorp"], "at": Vector2(960, 900)},
	"nebel": {"key": "board_nebel", "rep": "rep_nebel", "name": "나루터 게시판", "mons": ["lakeslime", "crab", "wisp"], "at": Vector2(757, 668)},
	"waitvil": {"key": "board_waitvil", "rep": "rep_waitvil", "name": "기다림 마을 게시판", "mons": ["boar", "paper"], "at": Vector2(1597, 552)},
	"termen": {"key": "board_termen", "rep": "rep_termen", "name": "테르멘 게시판", "mons": ["snow", "penguin", "icebat"], "at": Vector2(815, 805)},
	"capital": {"key": "board_capital", "rep": "rep_capital", "name": "왕도 게시판", "mons": ["ticket", "mimic", "paper"], "at": Vector2(1780, 905)},
	"morel": {"key": "board_morel", "rep": "rep_morel", "name": "모렐 마을 게시판", "mons": ["poison", "roar", "treant"], "at": Vector2(905, 805)},
}
const EXP_EACH := {"slime": 4.0, "rat": 5.0, "bee": 5.0, "poison": 8.0, "roar": 9.0, "treant": 11.0, "cactus": 14.0, "scorp": 16.0, "snow": 18.0, "penguin": 17.0, "icebat": 17.0, "lakeslime": 26.0, "crab": 28.0, "wisp": 27.0, "boar": 34.0, "paper": 40.0, "ticket": 44.0, "mimic": 48.0}


## 지금 구역의 게시판 설정(없으면 엘름하임 것)
static func board_cfg(w: Node) -> Dictionary:
	return BOARDS.get(w.area_id, BOARDS["town"])


static func board(w: Node) -> Array:
	var key: String = board_cfg(w)["key"]
	if not w.flags.has(key):
		w.flags[key] = [new_board(w), new_board(w), new_board(w)]
	return w.flags[key]


static func rep(w: Node) -> int:
	return int(w.flags.get(board_cfg(w)["rep"], 0))


static func new_board(w: Node) -> Dictionary:
	var mons: Array = board_cfg(w)["mons"]
	var m: String = mons[randi() % mons.size()]
	var drop: String = DROPS[m][0]
	var collect := randf() < 0.45
	var need: int = (3 + randi() % 4) if collect else (6 + randi() % 7)
	var g: float = (GOLD[m][0] + GOLD[m][1]) / 2.0
	var mult := 1.5 if rep(w) >= 20 else 1.0
	var exp_each: float = EXP_EACH[m]
	if collect:
		return {"kind": "collect", "tgt": drop, "need": need, "gold": int(round((need * g * 3.2 + 10) * mult)), "exp": int(round(need * exp_each * 1.6))}
	return {"kind": "kill", "tgt": m, "need": need, "base": int(w.kills.get(m, 0)),
		"gold": int(round((need * g * 1.6 + 10) * mult)), "exp": int(round(need * exp_each * 0.9))}


static func board_title(b: Dictionary) -> String:
	if b["kind"] == "kill":
		return "%s %d마리 퇴치" % [MON_NAMES[b["tgt"]], int(b["need"])]
	return "%s %d개 납품" % [NAMES[b["tgt"]], int(b["need"])]


static func board_prog(w: Node, b: Dictionary) -> int:
	if b["kind"] == "kill":
		return min(int(b["need"]), int(w.kills.get(b["tgt"], 0)) - int(b["base"]))
	return min(int(b["need"]), int(w.items.get(b["tgt"], 0)))


static func rep_name(w: Node) -> String:
	var v := rep(w)
	var n: String = REP[0][1]
	for r: Array in REP:
		if v >= int(r[0]):
			n = r[1]
	return n


## 게시판 의뢰를 끝낸다. 끝냈으면 참.
static func board_turn_in(w: Node, i: int) -> bool:
	var b: Dictionary = board(w)[i]
	if board_prog(w, b) < int(b["need"]):
		return false
	if b["kind"] == "collect":
		w.items[b["tgt"]] = int(w.items.get(b["tgt"], 0)) - int(b["need"])
	give(w, {"gold": b["gold"], "exp": b["exp"]})
	var rk: String = board_cfg(w)["rep"]
	w.flags[rk] = int(w.flags.get(rk, 0)) + 1
	board(w)[i] = new_board(w)
	w._save()
	return true
