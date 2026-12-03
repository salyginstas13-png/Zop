repeat task.wait() until game:IsLoaded()

local Players=game:GetService("Players")
local RunService=game:GetService("RunService")
local Lighting=game:GetService("Lighting")
local MarketplaceService=game:GetService("MarketplaceService")
local HttpService=game:GetService("HttpService")
local UserInputService=game:GetService("UserInputService")
local ReplicatedStorage=game:GetService("ReplicatedStorage")
local SoundService=game:GetService("SoundService")
local TweenService=game:GetService("TweenService")
local Stats=game:GetService("Stats")
local CoreGui=game:GetService("CoreGui")

repeat task.wait() until Players.LocalPlayer
local LocalPlayer=Players.LocalPlayer

pcall(function() RunService:UnbindFromRenderStep("Litvin_ThirdPersonCam") end)
pcall(function() RunService:UnbindFromRenderStep("Litvin_NoclipCamSync") end)
pcall(function() RunService:UnbindFromRenderStep("Litvin_AntiSpectateRestore") end)
pcall(function() RunService:UnbindFromRenderStep("Litvin_CameraMods") end)

local function safeHttpGet(url,timeoutSec)
	local limit=timeoutSec or 3.5
	local done,result=false,nil

	task.spawn(function()
		local ok,res=pcall(function() return game:HttpGet(url) end)
		if ok and type(res)=="string" and #res>50 then
			result=res
			done=true
			return
		end
		local req=(type(request)=="function" and request) or (type(http_request)=="function" and http_request) or (syn and syn.request)
		if req then
			local ok2,r=pcall(req,{Url=url,Method="GET"})
			if ok2 and type(r)=="table" and type(r.Body)=="string" and #r.Body>50 then
				result=r.Body
			end
		end
		done=true
	end)

	local startT=os.clock()
	while not done and (os.clock()-startT)<limit do
		task.wait(0.05)
	end
	return result
end

local WindUI=nil
for _,u in ipairs({
	"https://github.com/Footagesus/WindUI/releases/latest/download/main.lua",
	"https://raw.githubusercontent.com/Footagesus/WindUI/main/dist/main.lua",
	"https://cdn.jsdelivr.net/gh/Footagesus/WindUI@main/dist/main.lua"
}) do
	local body=safeHttpGet(u,3.5)
	if body and #body>5000 and not body:find("404: Not Found") then
		local fn=loadstring(body)
		if fn then
			local okRun,lib=pcall(fn)
			if okRun and type(lib)=="table" then
				WindUI=lib
				break
			end
		end
	end
end
if not WindUI then return end

local DEFAULT_WHITE=Color3.fromRGB(255,255,255)
local InitialClockTime=Lighting.ClockTime
local InitialCameraFov=(workspace.CurrentCamera and workspace.CurrentCamera.FieldOfView) or 70

local State={
	SilentAim=false,SilentTeamCheck=true,SilentMode="Head",HitChance=100,ShowCircle=false,CircleColor=DEFAULT_WHITE,CircleFill=14,CircleRadius=100,NoRecoil=false,
	EspBox=false,EspTeamCheck=true,EspBoxColor=DEFAULT_WHITE,ShowNicknameEsp=true,ShowHpEsp=true,ShowGunEsp=true,ShowDistanceEsp=true,TextEspColor=DEFAULT_WHITE,
	SelfChams=false,SelfChamsStyle="ForceField",SelfChamsColor=DEFAULT_WHITE,
	ChinaHat=false,ChinaHatColor=DEFAULT_WHITE,ChinaHatTransparency=35,
	LandingCircle=false,LandingCircleColor=DEFAULT_WHITE,
	TrailEnabled=false,TrailColor=DEFAULT_WHITE,
	Lines=false,LinesColor=DEFAULT_WHITE,LinesDistance=100,
	InvisSmoke=false,NoFlash=false,
	ArrayList=false,
	TimeOfDay=math.clamp(math.floor(InitialClockTime+0.5),0,24),
	FpsBoost=false,PingOpt=false,Spinbot=false,SpinSpeed=50,ThirdPerson=false,NoFreeze=false,AntiSpectate=false,AutoWin=false,
	AspectRatio=false,AspectRatioValue=100,CustomFov=false,CustomFovValue=70,
	CustomCrosshair=false,SpinCustomCrosshair=false,CustomChColor=DEFAULT_WHITE,CustomChSize=13,CustomChSpeed=8,CustomChThick=3,
	WalkSpeed=16,JumpPower=50,FlySpeed=50,FlyEnabled=false,InfiniteJump=false,NoclipEnabled=false,
	SoundsType="Hitsound",Hitsounds=false,HitsoundType="Neverlose",SoundVolume=3,
	ThemeColor=DEFAULT_WHITE,Language="Русский"
}

local UI={}
local Unloaded,isLoadingConfig,timeChangedByUser,infiniteYieldInjected=false,false,false,false
local ScriptStartTick=tick()
local Connections,Threads={},{}
local function trackConn(c) if c then table.insert(Connections,c) end return c end
local function trackThread(fn) local t=task.spawn(fn) table.insert(Threads,t) return t end

local Languages={
	["Русский"]={
		Main="Main",Combat="Combat",Visuals="Visuals",Misc="Misc",Player="Player",Settings="Settings",
		PlayerInfo="Player Info",PlaceInfo="Place Info",FpsPingInfo="Fps & Ping Info",ScriptInfo="Script Info",
		Nick="Ник",Age="Возраст аккаунта",Days="дн.",Injector="Инжектор",
		PlaceName="Плейс",PlaceOnline="Онлайн плейса",ServerOnline="Онлайн сервера",
		FpsLabel="FPS",PingLabel="Пинг",Ms="мс",
		Release="Релиз: 1 декабря",Stealer="Нет стиллера",Status="Статус: Defusal Safe",
		SilentAim="Aimbot",SilentTeamCheck="Aimbot Team Check",SilentMode="Aimbot Mode",HitChance="Hit Chance",
		ShowCircle="Show Aimbot Circle",CircleColor="Aimbot Circle Color",CircleFill="Сила заливки круга",CircleSize="Размер круга",NoRecoil="No Recoil",
		EspBox="Esp Box",EspTeamCheck="Esp Team Check",EspBoxColor="Esp Box Color",ShowNicknameEsp="Show Nickname Esp",ShowHpEsp="Show Hp Esp",ShowGunEsp="Show Gun Esp",ShowDistanceEsp="Show Distance Esp",TextEspColor="Text Esp Color",
		SelfChams="Self Chams",SelfChamsStyle="Self Chams Style",SelfChamsColor="Self Chams Color",
		ChinaHat="China Hat",ChinaHatColor="China Hat Color",ChinaHatTransparency="China Hat Transparency",
		LandingCircle="Landing Circle",LandingCircleColor="Landing Circle Color",
		Trail="Trail",TrailColor="Trail Color",
		Lines="Lines",LinesColor="Lines Color",LinesDistance="Дистанция линий",
		InvisSmoke="Invis Smoke",NoFlash="No Flash",
		ArrayList="Array List",
		TimeOfDay="Время суток",FpsBoost="Fps Boost",PingOpt="Ping Optimization",
		Spinbot="Spinbot",SpinSpeed="Spinbot Speed",ThirdPerson="Third Person",NoFreeze="No Freeze",AntiSpectate="Anti Spectate",AutoWin="Auto Win",InfiniteYield="Infinite Yield",
		AspectRatio="Aspect Ratio",AspectRatioValue="Aspect Ratio Value",CustomFov="Custom Fov",CustomFovValue="Fov Value",
		CustomCrosshair="Custom Crosshair",SpinCustomCrosshair="Spin Custom Crosshair",CustomChColor="Цвет кастомного прицела",CustomChSize="Размер кастомного прицела",CustomChSpeed="Скорость вращения прицела",CustomChThick="Жирность кастомного прицела",
		WalkSpeed="Walk Speed",JumpPower="Jump Power",FlySpeed="Fly Speed",Fly="Fly",InfiniteJump="Infinite Jump",Noclip="Noclip",
		SoundsType="Sounds Type",HitsoundType="Выбор звука",SoundVolume="Громкость звуков",
		LangTitle="Язык / Language",ConfigName="Название конфига",
		SelectConfig="Выбор конфига",SaveCfg="Сохранить конфиг",LoadCfg="Загрузить конфиг",
		DeleteCfg="Удалить конфиг",ThemeColor="Theme Color",Unload="Unload Script",
		IYOnce="Infinite Yield уже заинжекчен",IYDone="Infinite Yield успешно заинжекчен"
	},
	["English"]={
		Main="Main",Combat="Combat",Visuals="Visuals",Misc="Misc",Player="Player",Settings="Settings",
		PlayerInfo="Player Info",PlaceInfo="Place Info",FpsPingInfo="Fps & Ping Info",ScriptInfo="Script Info",
		Nick="Nickname",Age="Account Age",Days="days",Injector="Executor",
		PlaceName="Place",PlaceOnline="Place Online",ServerOnline="Server Online",
		FpsLabel="FPS",PingLabel="Ping",Ms="ms",
		Release="Release: December 1",Stealer="No Stealer",Status="Status: Defusal Safe",
		SilentAim="Aimbot",SilentTeamCheck="Aimbot Team Check",SilentMode="Aimbot Mode",HitChance="Hit Chance",
		ShowCircle="Show Aimbot Circle",CircleColor="Aimbot Circle Color",CircleFill="Circle Fill Opacity",CircleSize="Circle Size",NoRecoil="No Recoil",
		EspBox="Esp Box",EspTeamCheck="Esp Team Check",EspBoxColor="Esp Box Color",ShowNicknameEsp="Show Nickname Esp",ShowHpEsp="Show Hp Esp",ShowGunEsp="Show Gun Esp",ShowDistanceEsp="Show Distance Esp",TextEspColor="Text Esp Color",
		SelfChams="Self Chams",SelfChamsStyle="Self Chams Style",SelfChamsColor="Self Chams Color",
		ChinaHat="China Hat",ChinaHatColor="China Hat Color",ChinaHatTransparency="China Hat Transparency",
		LandingCircle="Landing Circle",LandingCircleColor="Landing Circle Color",
		Trail="Trail",TrailColor="Trail Color",
		Lines="Lines",LinesColor="Lines Color",LinesDistance="Lines Distance",
		InvisSmoke="Invis Smoke",NoFlash="No Flash",
		ArrayList="Array List",
		TimeOfDay="Time of Day",FpsBoost="Fps Boost",PingOpt="Ping Optimization",
		Spinbot="Spinbot",SpinSpeed="Spinbot Speed",ThirdPerson="Third Person",NoFreeze="No Freeze",AntiSpectate="Anti Spectate",AutoWin="Auto Win",InfiniteYield="Infinite Yield",
		AspectRatio="Aspect Ratio",AspectRatioValue="Aspect Ratio Value",CustomFov="Custom Fov",CustomFovValue="Fov Value",
		CustomCrosshair="Custom Crosshair",SpinCustomCrosshair="Spin Custom Crosshair",CustomChColor="Custom Crosshair Color",CustomChSize="Custom Crosshair Size",CustomChSpeed="Custom Crosshair Speed",CustomChThick="Custom Crosshair Thickness",
		WalkSpeed="Walk Speed",JumpPower="Jump Power",FlySpeed="Fly Speed",Fly="Fly",InfiniteJump="Infinite Jump",Noclip="Noclip",
		SoundsType="Sounds Type",HitsoundType="Sound Type",SoundVolume="Sound Volume",
		LangTitle="Language",ConfigName="Config Name",
		SelectConfig="Select Config",SaveCfg="Save Config",LoadCfg="Load Config",
		DeleteCfg="Delete Config",ThemeColor="Theme Color",Unload="Unload Script",
		IYOnce="Infinite Yield is already injected",IYDone="Infinite Yield injected"
	},
	["العربية"]={
		Main="Main",Combat="Combat",Visuals="Visuals",Misc="Misc",Player="Player",Settings="Settings",
		PlayerInfo="Player Info",PlaceInfo="Place Info",FpsPingInfo="Fps & Ping Info",ScriptInfo="Script Info",
		Nick="الاسم",Age="عمر الحساب",Days="يوم",Injector="الحاقن",
		PlaceName="الماب",PlaceOnline="المتصلون بالماب",ServerOnline="متصلو السيرفر",
		FpsLabel="FPS",PingLabel="البنق",Ms="ms",
		Release="الإصدار: 1 ديسمبر",Stealer="بدون ستيلر",Status="الحالة: Defusal Safe",
		SilentAim="Aimbot",SilentTeamCheck="Aimbot Team Check",SilentMode="Aimbot Mode",HitChance="Hit Chance",
		ShowCircle="Show Aimbot Circle",CircleColor="Aimbot Circle Color",CircleFill="قوة لون الدائرة",CircleSize="حجم الدائرة",NoRecoil="No Recoil",
		EspBox="Esp Box",EspTeamCheck="Esp Team Check",EspBoxColor="Esp Box Color",ShowNicknameEsp="Show Nickname Esp",ShowHpEsp="Show Hp Esp",ShowGunEsp="Show Gun Esp",ShowDistanceEsp="Show Distance Esp",TextEspColor="Text Esp Color",
		SelfChams="Self Chams",SelfChamsStyle="Self Chams Style",SelfChamsColor="Self Chams Color",
		ChinaHat="China Hat",ChinaHatColor="China Hat Color",ChinaHatTransparency="China Hat Transparency",
		LandingCircle="Landing Circle",LandingCircleColor="Landing Circle Color",
		Trail="Trail",TrailColor="Trail Color",
		Lines="Lines",LinesColor="Lines Color",LinesDistance="مسافة الخطوط",
		InvisSmoke="Invis Smoke",NoFlash="No Flash",
		ArrayList="Array List",
		TimeOfDay="وقت اليوم",FpsBoost="Fps Boost",PingOpt="Ping Optimization",
		Spinbot="Spinbot",SpinSpeed="Spinbot Speed",ThirdPerson="Third Person",NoFreeze="No Freeze",AntiSpectate="Anti Spectate",AutoWin="Auto Win",InfiniteYield="Infinite Yield",
		AspectRatio="Aspect Ratio",AspectRatioValue="Aspect Ratio Value",CustomFov="Custom Fov",CustomFovValue="Fov Value",
		CustomCrosshair="Custom Crosshair",SpinCustomCrosshair="Spin Custom Crosshair",CustomChColor="لون المؤشر المخصص",CustomChSize="حجم المؤشر المخصص",CustomChSpeed="سرعة دوران المؤشر",CustomChThick="سمك المؤشر المخصص",
		WalkSpeed="Walk Speed",JumpPower="Jump Power",FlySpeed="Fly Speed",Fly="Fly",InfiniteJump="Infinite Jump",Noclip="Noclip",
		SoundsType="Sounds Type",HitsoundType="نوع الصوت",SoundVolume="مستوى الصوت",
		LangTitle="اللغة / Language",ConfigName="اسم الكونفق",
		SelectConfig="اختر الكونفق",SaveCfg="حفظ الكونفق",LoadCfg="تحميل الكونفق",
		DeleteCfg="حذف الكونفق",ThemeColor="Theme Color",Unload="Unload Script",
		IYOnce="تم حقن Infinite Yield مسبقاً",IYDone="تم حقن Infinite Yield"
	},
	["中文"]={
		Main="Main",Combat="Combat",Visuals="Visuals",Misc="Misc",Player="Player",Settings="Settings",
		PlayerInfo="Player Info",PlaceInfo="Place Info",FpsPingInfo="Fps & Ping Info",ScriptInfo="Script Info",
		Nick="昵称",Age="账号天数",Days="天",Injector="注入器",
		PlaceName="游戏名称",PlaceOnline="游戏在线",ServerOnline="服务器在线",
		FpsLabel="FPS",PingLabel="延迟",Ms="ms",
		Release="发布日期: 12月1日",Stealer="无盗号木马",Status="状态: Defusal Safe",
		SilentAim="Aimbot",SilentTeamCheck="Aimbot Team Check",SilentMode="Aimbot Mode",HitChance="Hit Chance",
		ShowCircle="Show Aimbot Circle",CircleColor="Aimbot Circle Color",CircleFill="圆圈填充强度",CircleSize="圆圈大小",NoRecoil="No Recoil",
		EspBox="Esp Box",EspTeamCheck="Esp Team Check",EspBoxColor="Esp Box Color",ShowNicknameEsp="Show Nickname Esp",ShowHpEsp="Show Hp Esp",ShowGunEsp="Show Gun Esp",ShowDistanceEsp="Show Distance Esp",TextEspColor="Text Esp Color",
		SelfChams="Self Chams",SelfChamsStyle="Self Chams Style",SelfChamsColor="Self Chams Color",
		ChinaHat="China Hat",ChinaHatColor="China Hat Color",ChinaHatTransparency="China Hat Transparency",
		LandingCircle="Landing Circle",LandingCircleColor="Landing Circle Color",
		Trail="Trail",TrailColor="Trail Color",
		Lines="Lines",LinesColor="Lines Color",LinesDistance="射线显示距离",
		InvisSmoke="Invis Smoke",NoFlash="No Flash",
		ArrayList="Array List",
		TimeOfDay="时间调节",FpsBoost="Fps Boost",PingOpt="Ping Optimization",
		Spinbot="Spinbot",SpinSpeed="Spinbot Speed",ThirdPerson="Third Person",NoFreeze="No Freeze",AntiSpectate="Anti Spectate",AutoWin="Auto Win",InfiniteYield="Infinite Yield",
		AspectRatio="Aspect Ratio",AspectRatioValue="Aspect Ratio Value",CustomFov="Custom Fov",CustomFovValue="Fov Value",
		CustomCrosshair="Custom Crosshair",SpinCustomCrosshair="Spin Custom Crosshair",CustomChColor="自定义准星颜色",CustomChSize="自定义准星大小",CustomChSpeed="自定义准星转速",CustomChThick="自定义准星粗细",
		WalkSpeed="Walk Speed",JumpPower="Jump Power",FlySpeed="Fly Speed",Fly="Fly",InfiniteJump="Infinite Jump",Noclip="Noclip",
		SoundsType="Sounds Type",HitsoundType="音效选择",SoundVolume="音效音量",
		LangTitle="语言 / Language",ConfigName="配置名称",
		SelectConfig="选择配置",SaveCfg="保存配置",LoadCfg="加载配置",
		DeleteCfg="删除配置",ThemeColor="Theme Color",Unload="Unload Script",
		IYOnce="Infinite Yield 已经注入过了",IYDone="Infinite Yield 注入成功"
	},
	["한국어"]={
		Main="Main",Combat="Combat",Visuals="Visuals",Misc="Misc",Player="Player",Settings="Settings",
		PlayerInfo="Player Info",PlaceInfo="Place Info",FpsPingInfo="Fps & Ping Info",ScriptInfo="Script Info",
		Nick="닉네임",Age="계정 일수",Days="일",Injector="인젝터",
		PlaceName="플레이스",PlaceOnline="전체 동접",ServerOnline="서버 인원",
		FpsLabel="FPS",PingLabel="핑",Ms="ms",
		Release="출시: 12월 1일",Stealer="스틸러 없음",Status="상태: Defusal Safe",
		SilentAim="Aimbot",SilentTeamCheck="Aimbot Team Check",SilentMode="Aimbot Mode",HitChance="Hit Chance",
		ShowCircle="Show Aimbot Circle",CircleColor="Aimbot Circle Color",CircleFill="원 내부 색상 강도",CircleSize="원 크기",NoRecoil="No Recoil",
		EspBox="Esp Box",EspTeamCheck="Esp Team Check",EspBoxColor="Esp Box Color",ShowNicknameEsp="Show Nickname Esp",ShowHpEsp="Show Hp Esp",ShowGunEsp="Show Gun Esp",ShowDistanceEsp="Show Distance Esp",TextEspColor="Text Esp Color",
		SelfChams="Self Chams",SelfChamsStyle="Self Chams Style",SelfChamsColor="Self Chams Color",
		ChinaHat="China Hat",ChinaHatColor="China Hat Color",ChinaHatTransparency="China Hat Transparency",
		LandingCircle="Landing Circle",LandingCircleColor="Landing Circle Color",
		Trail="Trail",TrailColor="Trail Color",
		Lines="Lines",LinesColor="Lines Color",LinesDistance="라인 표시 거리",
		InvisSmoke="Invis Smoke",NoFlash="No Flash",
		ArrayList="Array List",
		TimeOfDay="시간 조절",FpsBoost="Fps Boost",PingOpt="Ping Optimization",
		Spinbot="Spinbot",SpinSpeed="Spinbot Speed",ThirdPerson="Third Person",NoFreeze="No Freeze",AntiSpectate="Anti Spectate",AutoWin="Auto Win",InfiniteYield="Infinite Yield",
		AspectRatio="Aspect Ratio",AspectRatioValue="Aspect Ratio Value",CustomFov="Custom Fov",CustomFovValue="Fov Value",
		CustomCrosshair="Custom Crosshair",SpinCustomCrosshair="Spin Custom Crosshair",CustomChColor="커스텀 조준선 색상",CustomChSize="커스텀 조준선 크기",CustomChSpeed="커스텀 조준선 회전 속도",CustomChThick="커스텀 조준선 굵기",
		WalkSpeed="Walk Speed",JumpPower="Jump Power",FlySpeed="Fly Speed",Fly="Fly",InfiniteJump="Infinite Jump",Noclip="Noclip",
		SoundsType="Sounds Type",HitsoundType="사운드 선택",SoundVolume="사운드 볼륨",
		LangTitle="언어 / Language",ConfigName="컨피그 이름",
		SelectConfig="컨피그 선택",SaveCfg="컨피그 저장",LoadCfg="컨피그 불러오기",
		DeleteCfg="컨피그 삭제",ThemeColor="Theme Color",Unload="Unload Script",
		IYOnce="Infinite Yield가 이미 인젝션되었습니다",IYDone="Infinite Yield 인젝션 완료"
	}
}

local function L(key)
	local pack=Languages[State.Language] or Languages["Русский"]
	return pack[key] or Languages["English"][key] or key
end

local function isDefaultWhite(col) return col.R>0.94 and col.G>0.94 and col.B>0.94 end
local function colorsEqual(a,b) return a and b and math.abs(a.R-b.R)<0.01 and math.abs(a.G-b.G)<0.01 and math.abs(a.B-b.B)<0.01 end
local guiParent=(type(gethui)=="function" and select(2,pcall(gethui))) or CoreGui

for _,old in ipairs(guiParent:GetChildren()) do
	if old:IsA("ScreenGui") and old:GetAttribute("LitvinHouseBtnGui")==true then
		pcall(function() old:Destroy() end)
	end
end

local function hideWindOpenPill()
	pcall(function()
		for _,gui in ipairs(guiParent:GetChildren()) do
			if gui:IsA("ScreenGui") and gui.Name:lower():find("windui") then
				for _,obj in ipairs(gui:GetDescendants()) do
					if obj:IsA("TextLabel") and obj.Text=="Litvin" then
						local pill=obj.Parent
						while pill and pill~=gui do
							if (pill:IsA("Frame") or pill:IsA("TextButton") or pill:IsA("ImageButton") or pill:IsA("CanvasGroup"))
								and pill.AbsoluteSize.Y>18 and pill.AbsoluteSize.Y<=60
								and pill.AbsoluteSize.X>50 and pill.AbsoluteSize.X<=280 then
								pill.Visible=false
							end
							pill=pill.Parent
						end
					end
				end
			end
		end
	end)
end

local isApplyingTheme=false
local function applyWindTheme(accentCol)
	if isApplyingTheme or typeof(accentCol)~="Color3" then return end
	isApplyingTheme=true
	State.ThemeColor=accentCol
	local outlineCol=isDefaultWhite(accentCol) and Color3.fromRGB(58,58,68) or accentCol
	pcall(function()
		WindUI:AddTheme({
			Name="LitvinDark",Accent=accentCol,Dialog=Color3.fromRGB(20,20,24),Outline=outlineCol,
			Text=Color3.fromRGB(245,245,248),Placeholder=Color3.fromRGB(145,145,155),
			Background=Color3.fromRGB(14,14,17),Button=Color3.fromRGB(32,32,38),Icon=accentCol
		})
		WindUI:SetTheme("LitvinDark")
	end)
	hideWindOpenPill()
	isApplyingTheme=false
end

applyWindTheme(State.ThemeColor)

local Window=WindUI:CreateWindow({
	Title="Litvin",
	SubTitle="Universal",
	Author="Universal",
	Icon="zap",
	Folder="Litvin",
	Size=UDim2.fromOffset(600,420),
	Transparent=true,
	Theme="LitvinDark",
	SideBarWidth=165,
	HideSearchBar=true,
	ScrollBarEnabled=true
})

pcall(function()
	Window:EditOpenButton({
		Title="Litvin",Icon="zap",CornerRadius=UDim.new(1,0),StrokeThickness=0,
		Color=ColorSequence.new(Color3.fromRGB(14,14,17),Color3.fromRGB(14,14,17)),
		OnlyMobile=false,Enabled=false,Draggable=false
	})
end)

trackThread(function()
	for _=1,8 do
		hideWindOpenPill()
		task.wait(0.25)
	end
end)

-- Custom House Open Button
local HouseBtnGui=Instance.new("ScreenGui")
HouseBtnGui.Name="Litvin_HouseOpenGui"
HouseBtnGui.IgnoreGuiInset=true
HouseBtnGui.ResetOnSpawn=false
HouseBtnGui.DisplayOrder=2147483647
HouseBtnGui:SetAttribute("LitvinHouseBtnGui",true)
HouseBtnGui.Parent=guiParent

local function tweenBtn(obj,t,props)
	local tw=TweenService:Create(obj,TweenInfo.new(t,Enum.EasingStyle.Quart,Enum.EasingDirection.Out),props)
	tw:Play()
	return tw
end

local function buildHouseIcon(parent,sizePx,col)
	local wrap=Instance.new("Frame")
	wrap.BackgroundTransparency=1
	wrap.AnchorPoint=Vector2.new(0.5,0.5)
	wrap.Position=UDim2.fromScale(0.5,0.5)
	wrap.Size=UDim2.fromOffset(sizePx,sizePx)
	wrap.ZIndex=parent.ZIndex+2
	wrap.Parent=parent

	local s=sizePx/24
	local function bar(x,y,w,h,rot)
		local f=Instance.new("Frame",wrap)
		f.BackgroundColor3=col or Color3.new(1,1,1)
		f.BorderSizePixel=0
		f.AnchorPoint=Vector2.new(0.5,0.5)
		f.Position=UDim2.fromOffset(x*s,y*s)
		f.Size=UDim2.fromOffset(math.max(1.5,w*s),math.max(1.5,h*s))
		f.Rotation=rot or 0
		f.ZIndex=wrap.ZIndex+1
		Instance.new("UICorner",f).CornerRadius=UDim.new(1,0)
		return f
	end

	bar(8.1,8.3,10.2,1.85,-40)
	bar(15.9,8.3,10.2,1.85,40)
	bar(6.2,14.6,1.85,9.2,0)
	bar(17.8,14.6,1.85,9.2,0)
	bar(12,18.4,13.4,1.85,0)

	local door=Instance.new("Frame",wrap)
	door.BackgroundTransparency=1
	door.AnchorPoint=Vector2.new(0.5,0.5)
	door.Position=UDim2.fromOffset(12*s,15.6*s)
	door.Size=UDim2.fromOffset(4.8*s,5.6*s)
	door.ZIndex=wrap.ZIndex+1
	Instance.new("UICorner",door).CornerRadius=UDim.new(0.3,0)
	local dSt=Instance.new("UIStroke",door)
	dSt.Color=col or Color3.new(1,1,1)
	dSt.Thickness=1.5

	return wrap
end

local DEFAULT_HOUSE_POS=UDim2.fromOffset(44,126)

local HouseOpenBtn=Instance.new("TextButton")
HouseOpenBtn.Name="LitvinHouseOpenButton"
HouseOpenBtn.AnchorPoint=Vector2.new(0.5,0.5)
HouseOpenBtn.Position=DEFAULT_HOUSE_POS
HouseOpenBtn.Size=UDim2.fromOffset(44,44)
HouseOpenBtn.BackgroundColor3=Color3.fromRGB(28,30,36)
HouseOpenBtn.BackgroundTransparency=0.22
HouseOpenBtn.BorderSizePixel=0
HouseOpenBtn.Text=""
HouseOpenBtn.AutoButtonColor=false
HouseOpenBtn.ZIndex=100
HouseOpenBtn.Parent=HouseBtnGui
Instance.new("UICorner",HouseOpenBtn).CornerRadius=UDim.new(1,0)

local HouseBtnScale=Instance.new("UIScale",HouseOpenBtn)
HouseBtnScale.Scale=1

local HouseBtnStroke=Instance.new("UIStroke",HouseOpenBtn)
HouseBtnStroke.Color=Color3.fromRGB(255,255,255)
HouseBtnStroke.Transparency=0.68
HouseBtnStroke.Thickness=1.2

buildHouseIcon(HouseOpenBtn,20,Color3.fromRGB(255,255,255))

local windowVisibleState=true
local function toggleLitvinWindow()
	local toggledViaApi=false
	pcall(function()
		if not windowVisibleState and type(Window.Open)=="function" then
			Window:Open()
			toggledViaApi=true
		elseif windowVisibleState and type(Window.Close)=="function" then
			Window:Close()
			toggledViaApi=true
		elseif type(Window.Toggle)=="function" then
			Window:Toggle()
			toggledViaApi=true
		end
	end)
	windowVisibleState=not windowVisibleState
	pcall(function()
		for _,gui in ipairs(guiParent:GetChildren()) do
			if gui:IsA("ScreenGui") and gui~=HouseBtnGui and gui.Name:lower():find("windui") then
				gui.Enabled=windowVisibleState
				if not toggledViaApi then
					for _,child in ipairs(gui:GetChildren()) do
						if child:IsA("GuiObject") and child.AbsoluteSize.X>200 and child.AbsoluteSize.Y>150 then
							child.Visible=windowVisibleState
						end
					end
				end
			end
		end
	end)
	hideWindOpenPill()
end

do
	local dragging=false
	local moved=false
	local dragStart,startPos

	trackConn(HouseOpenBtn.InputBegan:Connect(function(inp)
		if inp.UserInputType==Enum.UserInputType.MouseButton1 or inp.UserInputType==Enum.UserInputType.Touch then
			dragging=true
			moved=false
			dragStart=inp.Position
			startPos=HouseOpenBtn.Position
			tweenBtn(HouseBtnScale,0.12,{Scale=0.92})
		end
	end))

	trackConn(UserInputService.InputChanged:Connect(function(inp)
		if dragging and (inp.UserInputType==Enum.UserInputType.MouseMovement or inp.UserInputType==Enum.UserInputType.Touch) then
			local delta=inp.Position-dragStart
			if delta.Magnitude>5 then
				moved=true
			end
			HouseOpenBtn.Position=UDim2.new(startPos.X.Scale,startPos.X.Offset+delta.X,startPos.Y.Scale,startPos.Y.Offset+delta.Y)
		end
	end))

	trackConn(UserInputService.InputEnded:Connect(function(inp)
		if dragging and (inp.UserInputType==Enum.UserInputType.MouseButton1 or inp.UserInputType==Enum.UserInputType.Touch) then
			dragging=false
			tweenBtn(HouseBtnScale,0.12,{Scale=1})
			if not moved and not Unloaded then
				toggleLitvinWindow()
			end
		end
	end))
end

local ExecutorName="Unknown"
pcall(function()
	if type(identifyexecutor)=="function" then ExecutorName=tostring(identifyexecutor())
	elseif type(getexecutorname)=="function" then ExecutorName=tostring(getexecutorname()) end
end)

local PlaceNameText,PlaceOnlineText=game.Name,"..."
trackThread(function()
	task.wait(0.3)
	pcall(function()
		local info=MarketplaceService:GetProductInfo(game.PlaceId)
		if type(info)=="table" and info.Name then PlaceNameText=tostring(info.Name) end
	end)
	local body=safeHttpGet("https://games.roblox.com/v1/games?universeIds="..tostring(game.GameId),2.5)
	if body then
		local okJ,dec=pcall(function() return HttpService:JSONDecode(body) end)
		if okJ and type(dec)=="table" and type(dec.data)=="table" and dec.data[1] and dec.data[1].playing then
			PlaceOnlineText=tostring(dec.data[1].playing)
			return
		end
	end
	PlaceOnlineText=tostring(#Players:GetPlayers())
end)

UI.TabMain=Window:Tab({Title=L("Main"),Icon="house"})
UI.TabCombat=Window:Tab({Title=L("Combat"),Icon="crosshair"})
UI.TabVisuals=Window:Tab({Title=L("Visuals"),Icon="eye"})
UI.TabMisc=Window:Tab({Title=L("Misc"),Icon="wrench"})
UI.TabPlayer=Window:Tab({Title=L("Player"),Icon="user"})
UI.TabSettings=Window:Tab({Title=L("Settings"),Icon="settings"})

UI.PlayerInfoPara=UI.TabMain:Paragraph({Title=L("PlayerInfo"),Desc=""})
UI.PlaceInfoPara=UI.TabMain:Paragraph({Title=L("PlaceInfo"),Desc=""})
UI.FpsPingPara=UI.TabMain:Paragraph({Title=L("FpsPingInfo"),Desc=""})
UI.ScriptInfoPara=UI.TabMain:Paragraph({Title=L("ScriptInfo"),Desc=""})

local currentFps,frameCounter,lastFpsClock=60,0,tick()
local function getPingMs()
	local ok,val=pcall(function() return math.floor(Stats.Network.ServerStatsItem["Data Ping"]:GetValue()+0.5) end)
	if ok and type(val)=="number" and val>0 then return val end
	local ok2,val2=pcall(function() return math.floor(LocalPlayer:GetNetworkPing()*1000+0.5) end)
	if ok2 and type(val2)=="number" and val2>=0 then return val2 end
	return 0
end

local function updateMainParagraphs()
	local srvOnline=tostring(#Players:GetPlayers()).." / "..tostring(Players.MaxPlayers)
	local pingVal=getPingMs()
	pcall(function()
		UI.PlayerInfoPara:SetTitle(L("PlayerInfo"))
		UI.PlayerInfoPara:SetDesc(L("Nick")..": "..LocalPlayer.Name.."\n"..L("Age")..": "..tostring(LocalPlayer.AccountAge).." "..L("Days").."\n"..L("Injector")..": "..ExecutorName)
		UI.PlaceInfoPara:SetTitle(L("PlaceInfo"))
		UI.PlaceInfoPara:SetDesc(L("PlaceName")..": "..PlaceNameText.."\n"..L("PlaceOnline")..": "..PlaceOnlineText.."\n"..L("ServerOnline")..": "..srvOnline)
		UI.FpsPingPara:SetTitle(L("FpsPingInfo"))
		UI.FpsPingPara:SetDesc(L("FpsLabel")..": "..tostring(currentFps).."\n"..L("PingLabel")..": "..tostring(pingVal).." "..L("Ms"))
		UI.ScriptInfoPara:SetTitle(L("ScriptInfo"))
		UI.ScriptInfoPara:SetDesc(L("Release").."\n"..L("Stealer").."\n"..L("Status"))
	end)
end

updateMainParagraphs()
trackThread(function()
	while not Unloaded do updateMainParagraphs() task.wait(0.6) end
end)

-- Aspect Ratio & Custom Fov Camera Pipeline
local wasCustomFovActive=false
local function applyCameraMods()
	if Unloaded then return end
	local cam=workspace.CurrentCamera
	if not cam then return end

	if State.CustomFov then
		wasCustomFovActive=true
		local targetFov=math.clamp(tonumber(State.CustomFovValue) or 70,30,120)
		if math.abs(cam.FieldOfView-targetFov)>0.01 then
			cam.FieldOfView=targetFov
		end
	elseif wasCustomFovActive then
		wasCustomFovActive=false
		cam.FieldOfView=InitialCameraFov
	end

	if State.AspectRatio then
		local ratio=math.clamp(tonumber(State.AspectRatioValue) or 100,40,150)/100
		if math.abs(ratio-1)>0.005 then
			local baseCF=cam.CFrame
			local px,py,pz,r00,r01,r02,r10,r11,r12,r20,r21,r22=baseCF:GetComponents()
			cam.CFrame=CFrame.new(
				px,py,pz,
				r00*ratio,r01,r02,
				r10*ratio,r11,r12,
				r20*ratio,r21,r22
			)
		end
	end
end

RunService:BindToRenderStep("Litvin_CameraMods",Enum.RenderPriority.Last.Value+5,applyCameraMods)

-- Defusal FPS Real Health Reader
local function getRealPlayerHealth(plr,char,hum)
	local maxHp=(hum and hum.MaxHealth>0) and hum.MaxHealth or 100
	local hp=hum and hum.Health or nil

	if char then
		for _,attr in ipairs({"Health","HP","CurrentHealth","CurrentHP"}) do
			local v=char:GetAttribute(attr)
			if type(v)=="number" then hp=v break end
		end
		local mAttr=char:GetAttribute("MaxHealth") or char:GetAttribute("MaxHP")
		if type(mAttr)=="number" and mAttr>0 then maxHp=mAttr end
	end

	if plr then
		for _,attr in ipairs({"Health","HP","CurrentHealth","CurrentHP"}) do
			local v=plr:GetAttribute(attr)
			if type(v)=="number" then hp=v break end
		end
		local mAttr=plr:GetAttribute("MaxHealth") or plr:GetAttribute("MaxHP")
		if type(mAttr)=="number" and mAttr>0 then maxHp=mAttr end

		for _,container in ipairs({char,plr,plr:FindFirstChild("Status"),plr:FindFirstChild("Data")}) do
			if container then
				for _,vn in ipairs({"Health","HP","CurrentHealth","CurrentHP"}) do
					local o=container:FindFirstChild(vn)
					if o and (o:IsA("NumberValue") or o:IsA("IntValue")) then
						hp=o.Value
						break
					end
				end
				for _,mvn in ipairs({"MaxHealth","MaxHP"}) do
					local mo=container:FindFirstChild(mvn)
					if mo and (mo:IsA("NumberValue") or mo:IsA("IntValue")) and mo.Value>0 then
						maxHp=mo.Value
						break
					end
				end
			end
		end
	end

	if hp==nil then hp=100 end
	if maxHp<=0 then maxHp=100 end
	return hp,maxHp
end

-- Defusal FPS Weapon Registry & No Recoil
local DefusalWeapons={}
local OrigWeaponAttrs=setmetatable({},{__mode="k"})
local OrigRecoilVals=setmetatable({},{__mode="k"})

pcall(function()
	for _,folderName in ipairs({"Weapons","Guns","Items","WeaponData","GunData"}) do
		local f=ReplicatedStorage:FindFirstChild(folderName)
		if f then
			for _,w in ipairs(f:GetChildren()) do
				DefusalWeapons[w.Name:lower()]=w.Name
			end
		end
	end
end)

local RecoilSpreadAttrList={
	"Recoil","RecoilX","RecoilY","Spread","JumpSpread","LadderSpread","LandSpread",
	"MoveSpread","CrouchSpread","CrouchRecoveryTime","FireSpread","Kickback","Bloom","Sway"
}

local function saveAndSetAttr(obj,attrName,newVal)
	local cur=obj:GetAttribute(attrName)
	if cur~=nil then
		OrigWeaponAttrs[obj]=OrigWeaponAttrs[obj] or {}
		if OrigWeaponAttrs[obj][attrName]==nil then
			OrigWeaponAttrs[obj][attrName]=cur
		end
		obj:SetAttribute(attrName,newVal)
	end
end

local function restoreAllWeaponAttrs()
	for obj,saved in pairs(OrigWeaponAttrs) do
		if obj and obj.Parent then
			for k,v in pairs(saved) do
				pcall(function() obj:SetAttribute(k,v) end)
			end
		end
	end
	table.clear(OrigWeaponAttrs)
end

local function patchRecoilContainer(container)
	if not container then return end
	for _,obj in ipairs(container:GetDescendants()) do
		for _,attr in ipairs(RecoilSpreadAttrList) do
			saveAndSetAttr(obj,attr,0)
		end
		if obj:IsA("NumberValue") or obj:IsA("IntValue") then
			local nl=obj.Name:lower()
			if nl:find("recoil") or nl:find("spread") or nl:find("kick") or nl:find("bloom") or nl:find("sway") or nl=="anglex" or nl=="angley" then
				if OrigRecoilVals[obj]==nil then OrigRecoilVals[obj]=obj.Value end
				obj.Value=0
			end
		end
	end
	for _,child in ipairs(container:GetChildren()) do
		for _,attr in ipairs(RecoilSpreadAttrList) do
			saveAndSetAttr(child,attr,0)
		end
	end
end

local function applyDefusalNoRecoil(enabled)
	State.NoRecoil=enabled
	pcall(function()
		if enabled then
			for _,folderName in ipairs({"Weapons","Guns","Items","WeaponData","GunData"}) do
				local f=ReplicatedStorage:FindFirstChild(folderName)
				if f then patchRecoilContainer(f) end
			end
			local ch=LocalPlayer.Character
			if ch then
				local tl=ch:FindFirstChildOfClass("Tool")
				if tl then patchRecoilContainer(tl) end
			end
			local bp=LocalPlayer:FindFirstChildOfClass("Backpack")
			if bp then patchRecoilContainer(bp) end
		else
			restoreAllWeaponAttrs()
			for obj,orig in pairs(OrigRecoilVals) do
				if obj and obj.Parent then obj.Value=orig end
			end
			table.clear(OrigRecoilVals)
		end
	end)
end

-- Defusal FPS Team Detection
local function getPlayerSideId(plr)
	if not plr then return nil end
	local attr=plr:GetAttribute("Team") or plr:GetAttribute("Side") or plr:GetAttribute("TeamSide") or plr:GetAttribute("Faction")
	if type(attr)=="string" and #attr>0 then
		return attr:lower()
	end
	local ch=plr.Character
	if ch then
		local cAttr=ch:GetAttribute("Team") or ch:GetAttribute("Side") or ch:GetAttribute("TeamSide")
		if type(cAttr)=="string" and #cAttr>0 then
			return cAttr:lower()
		end
	end
	for _,container in ipairs({plr,plr:FindFirstChild("Status"),plr:FindFirstChild("Data")}) do
		if container then
			for _,vn in ipairs({"Team","Side","TeamSide","Faction"}) do
				local o=container:FindFirstChild(vn)
				if o and o:IsA("StringValue") and #o.Value>0 then
					return o.Value:lower()
				end
			end
		end
	end
	if plr.Team~=nil then
		return plr.Team.Name:lower()
	end
	return nil
end

local function isInLobbyOrSpec(plr)
	local s=getPlayerSideId(plr)
	if not s or s=="" then return true end
	return s:find("lobby")~=nil or s:find("menu")~=nil or s:find("spectat")~=nil or s:find("neutral")~=nil
end

local function isSameTeam(plrA,plrB)
	if not plrA or not plrB then return false end
	if plrA==plrB then return true end
	local sA=getPlayerSideId(plrA)
	local sB=getPlayerSideId(plrB)
	if sA and sB and #sA>0 and #sB>0 then
		return sA==sB
	end
	if plrA.Team~=nil and plrB.Team~=nil then
		return plrA.Team==plrB.Team
	end
	if not plrA.Neutral and not plrB.Neutral and plrA.TeamColor==plrB.TeamColor then
		return true
	end
	return false
end

-- Invis Smoke & No Flash Systems
local OrigSmokeParticles=setmetatable({},{__mode="k"})
local OrigSmokeParts=setmetatable({},{__mode="k"})
local OrigFlashLighting=setmetatable({},{__mode="k"})
local OrigFlashGuis=setmetatable({},{__mode="k"})
local OrigFlashSounds=setmetatable({},{__mode="k"})
local OrigSoundEffects=setmetatable({},{__mode="k"})

local HitsoundIds={Neverlose="rbxassetid://8726881116",Skeet="rbxassetid://4817809188",Rust="rbxassetid://4764109000"}

local function hasKeyword(str,keywords)
	if type(str)~="string" or #str==0 then return false end
	local low=str:lower()
	for i=1,#keywords do
		if low:find(keywords[i],1,true) then
			return true
		end
	end
	return false
end

local SmokeKeywords={"smoke"}
local FlashKeywords={"flash","blind","tinnitus","earring","ringing","whiteout","concuss","stun"}

local function hasAncestorMatching(obj,keywords,stopAt)
	local cur=obj and obj.Parent
	while cur and cur~=stopAt and cur~=game do
		if hasKeyword(cur.Name,keywords) then
			return true
		end
		cur=cur.Parent
	end
	return false
end

local function processSmokeObject(obj)
	if not State.InvisSmoke or Unloaded or not obj or not obj.Parent then return end
	if obj:FindFirstAncestorOfClass("Tool") then return end
	if obj.Name:sub(1,7)=="Litvin_" then return end

	if obj:IsA("ParticleEmitter") or obj:IsA("Smoke") then
		if hasKeyword(obj.Name,SmokeKeywords) or hasAncestorMatching(obj,SmokeKeywords,workspace) then
			if OrigSmokeParticles[obj]==nil then
				OrigSmokeParticles[obj]=obj.Enabled
			end
			if obj.Enabled then
				obj.Enabled=false
			end
		end
	elseif obj:IsA("BasePart") then
		if hasKeyword(obj.Name,SmokeKeywords) or hasAncestorMatching(obj,SmokeKeywords,workspace) then
			local mdl=obj:FindFirstAncestorOfClass("Model")
			if not (mdl and Players:GetPlayerFromCharacter(mdl)) then
				if OrigSmokeParts[obj]==nil then
					OrigSmokeParts[obj]=obj.LocalTransparencyModifier
				end
				obj.LocalTransparencyModifier=1
			end
		end
	end
end

local function restoreAllSmoke()
	for obj,wasEnabled in pairs(OrigSmokeParticles) do
		if obj and obj.Parent then
			pcall(function() obj.Enabled=wasEnabled end)
		end
	end
	table.clear(OrigSmokeParticles)

	for part,origMod in pairs(OrigSmokeParts) do
		if part and part.Parent then
			pcall(function() part.LocalTransparencyModifier=origMod end)
		end
	end
	table.clear(OrigSmokeParts)
end

local function updateInvisSmoke(enabled)
	State.InvisSmoke=enabled
	if enabled then
		pcall(function()
			for _,d in ipairs(workspace:GetDescendants()) do
				processSmokeObject(d)
			end
		end)
	else
		restoreAllSmoke()
	end
end

local function isOwnHitsound(snd)
	local sid=tostring(snd.SoundId or "")
	for _,id in pairs(HitsoundIds) do
		if sid==id then return true end
	end
	return false
end

local function processFlashObject(obj)
	if not State.NoFlash or Unloaded or not obj or not obj.Parent then return end

	if obj:IsDescendantOf(Lighting) then
		if obj:IsA("ColorCorrectionEffect") then
			local isWhiteFlash=(obj.Brightness>0.35) or (obj.TintColor.R>0.92 and obj.TintColor.G>0.92 and obj.TintColor.B>0.92 and obj.Brightness>0.15)
			if hasKeyword(obj.Name,FlashKeywords) or isWhiteFlash then
				if OrigFlashLighting[obj]==nil then
					OrigFlashLighting[obj]={Enabled=obj.Enabled,Brightness=obj.Brightness}
				end
				obj.Enabled=false
				obj.Brightness=0
			end
		elseif obj:IsA("BlurEffect") and hasKeyword(obj.Name,FlashKeywords) then
			if OrigFlashLighting[obj]==nil then
				OrigFlashLighting[obj]={Enabled=obj.Enabled}
			end
			obj.Enabled=false
		end
	end

	local pg=LocalPlayer:FindFirstChildOfClass("PlayerGui")
	if pg and obj:IsDescendantOf(pg) and not obj:IsDescendantOf(guiParent) then
		if obj:IsA("ScreenGui") and hasKeyword(obj.Name,FlashKeywords) then
			if OrigFlashGuis[obj]==nil then
				OrigFlashGuis[obj]=obj.Enabled
			end
			obj.Enabled=false
		elseif obj:IsA("GuiObject") and (hasKeyword(obj.Name,FlashKeywords) or hasAncestorMatching(obj,FlashKeywords,pg)) then
			if OrigFlashGuis[obj]==nil then
				OrigFlashGuis[obj]=obj.Visible
			end
			obj.Visible=false
		end
	end

	if obj:IsA("Sound") and not isOwnHitsound(obj) then
		if hasKeyword(obj.Name,FlashKeywords) or hasAncestorMatching(obj,FlashKeywords,game) then
			if OrigFlashSounds[obj]==nil then
				OrigFlashSounds[obj]=obj.Volume
			end
			obj.Volume=0
			pcall(function() obj:Stop() end)
		end
	elseif obj:IsA("EqualizerSoundEffect") or obj:IsA("ReverbSoundEffect") or obj:IsA("FlangeSoundEffect") or obj:IsA("DistortionSoundEffect") then
		if obj:IsDescendantOf(SoundService) or hasKeyword(obj.Name,FlashKeywords) or hasAncestorMatching(obj,FlashKeywords,game) then
			if OrigSoundEffects[obj]==nil then
				OrigSoundEffects[obj]=obj.Enabled
			end
			obj.Enabled=false
		end
	end
end

local function restoreAllFlash()
	for obj,saved in pairs(OrigFlashLighting) do
		if obj and obj.Parent then
			pcall(function()
				if saved.Enabled~=nil then obj.Enabled=saved.Enabled end
				if saved.Brightness~=nil and obj:IsA("ColorCorrectionEffect") then obj.Brightness=saved.Brightness end
			end)
		end
	end
	table.clear(OrigFlashLighting)

	for obj,wasVis in pairs(OrigFlashGuis) do
		if obj and obj.Parent then
			pcall(function()
				if obj:IsA("ScreenGui") then obj.Enabled=wasVis
				elseif obj:IsA("GuiObject") then obj.Visible=wasVis end
			end)
		end
	end
	table.clear(OrigFlashGuis)

	for snd,origVol in pairs(OrigFlashSounds) do
		if snd and snd.Parent then
			pcall(function() snd.Volume=origVol end)
		end
	end
	table.clear(OrigFlashSounds)

	for eff,wasEnabled in pairs(OrigSoundEffects) do
		if eff and eff.Parent then
			pcall(function() eff.Enabled=wasEnabled end)
		end
	end
	table.clear(OrigSoundEffects)
end

local function updateNoFlash(enabled)
	State.NoFlash=enabled
	if enabled then
		pcall(function()
			for _,v in ipairs(Lighting:GetDescendants()) do processFlashObject(v) end
			for _,v in ipairs(SoundService:GetDescendants()) do processFlashObject(v) end
			for _,v in ipairs(workspace:GetDescendants()) do
				if v:IsA("Sound") or v:IsA("SoundEffect") then processFlashObject(v) end
			end
			local pg=LocalPlayer:FindFirstChildOfClass("PlayerGui")
			if pg then
				for _,v in ipairs(pg:GetDescendants()) do processFlashObject(v) end
			end
		end)
	else
		restoreAllFlash()
	end
end

trackConn(workspace.DescendantAdded:Connect(function(d)
	if Unloaded then return end
	if State.InvisSmoke then processSmokeObject(d) end
	if State.NoFlash and (d:IsA("Sound") or d:IsA("SoundEffect")) then processFlashObject(d) end
end))

trackConn(Lighting.DescendantAdded:Connect(function(d)
	if not Unloaded and State.NoFlash then processFlashObject(d) end
end))

trackConn(SoundService.DescendantAdded:Connect(function(d)
	if not Unloaded and State.NoFlash then processFlashObject(d) end
end))

task.spawn(function()
	local pg=LocalPlayer:WaitForChild("PlayerGui",10)
	if pg and not Unloaded then
		trackConn(pg.DescendantAdded:Connect(function(d)
			if not Unloaded and State.NoFlash then processFlashObject(d) end
		end))
	end
end)

-- No Freeze
local function applyNoFreeze(char)
	if not State.NoFreeze or Unloaded then return end
	local ch=char or LocalPlayer.Character
	if not ch then return end
	local hum=ch:FindFirstChildOfClass("Humanoid")
	local hrp=ch:FindFirstChild("HumanoidRootPart")

	pcall(function()
		for _,part in ipairs(ch:GetChildren()) do
			if part:IsA("BasePart") and part.Anchored then
				part.Anchored=false
			end
		end
		if hum then
			if not State.FlyEnabled and not State.AutoWin then
				hum.PlatformStand=false
			end
			hum.AutoRotate=true
			local targetWs=(State.WalkSpeed>16) and State.WalkSpeed or 16
			if hum.WalkSpeed<targetWs then
				hum.WalkSpeed=targetWs
			end
			hum.UseJumpPower=true
			local targetJp=(State.JumpPower>50) and State.JumpPower or 50
			if hum.JumpPower<targetJp then
				hum.JumpPower=targetJp
			end
		end
		for _,obj in ipairs({ch,LocalPlayer,LocalPlayer:FindFirstChild("Status"),LocalPlayer:FindFirstChild("Data")}) do
			if obj then
				for _,attr in ipairs({"Frozen","Freeze","IsFrozen","FreezeTime"}) do
					if obj:GetAttribute(attr)==true then obj:SetAttribute(attr,false)
					elseif type(obj:GetAttribute(attr))=="number" and obj:GetAttribute(attr)>0 then obj:SetAttribute(attr,0) end
				end
				if obj:GetAttribute("CanMove")==false then obj:SetAttribute("CanMove",true) end
				for _,vn in ipairs({"Frozen","Freeze","IsFrozen","FreezeTime"}) do
					local v=obj:FindFirstChild(vn)
					if v then
						if v:IsA("BoolValue") and v.Value then v.Value=false
						elseif (v:IsA("NumberValue") or v:IsA("IntValue")) and v.Value>0 then v.Value=0 end
					end
				end
				local cm=obj:FindFirstChild("CanMove")
				if cm and cm:IsA("BoolValue") and not cm.Value then cm.Value=true end
			end
		end
		if hrp and hrp.Anchored then
			hrp.Anchored=false
		end
	end)
end

-- Anti Spectate
local AntiSpecSavedCF=nil
local function applyAntiSpectate(enabled)
	State.AntiSpectate=enabled
	pcall(function() RunService:UnbindFromRenderStep("Litvin_AntiSpectateRestore") end)
	if enabled then
		RunService:BindToRenderStep("Litvin_AntiSpectateRestore",Enum.RenderPriority.First.Value,function()
			if AntiSpecSavedCF then
				local ch=LocalPlayer.Character
				local hrp=ch and ch:FindFirstChild("HumanoidRootPart")
				if hrp then
					hrp.CFrame=AntiSpecSavedCF
				end
				AntiSpecSavedCF=nil
			end
		end)
	else
		if AntiSpecSavedCF then
			local ch=LocalPlayer.Character
			local hrp=ch and ch:FindFirstChild("HumanoidRootPart")
			if hrp then hrp.CFrame=AntiSpecSavedCF end
			AntiSpecSavedCF=nil
		end
	end
end

-- Array List HUD (Strictly Top-Right Corner)
if guiParent:FindFirstChild("Litvin_ArrayListGui") then guiParent.Litvin_ArrayListGui:Destroy() end
local ArrayListGui=Instance.new("ScreenGui")
ArrayListGui.Name="Litvin_ArrayListGui"
ArrayListGui.IgnoreGuiInset=true
ArrayListGui.ResetOnSpawn=false
ArrayListGui.DisplayOrder=999994
ArrayListGui.Enabled=false
ArrayListGui.Parent=guiParent

local ArrayContainer=Instance.new("Frame")
ArrayContainer.AnchorPoint=Vector2.new(1,0)
ArrayContainer.Position=UDim2.new(1,-8,0,8)
ArrayContainer.Size=UDim2.fromOffset(220,420)
ArrayContainer.BackgroundTransparency=1
ArrayContainer.Parent=ArrayListGui

local ArrayRows={}
local function getActiveArrayModules()
	local mods={}
	local candidates={
		{State.SilentAim,"Aimbot"},
		{State.NoRecoil,"No Recoil"},
		{State.EspBox,"Esp Box"},
		{State.SelfChams,"Self Chams"},
		{State.ChinaHat,"China Hat"},
		{State.LandingCircle,"Landing Circle"},
		{State.TrailEnabled,"Trail"},
		{State.Lines,"Lines"},
		{State.InvisSmoke,"Invis Smoke"},
		{State.NoFlash,"No Flash"},
		{State.FpsBoost,"Fps Boost"},
		{State.PingOpt,"Ping Opt"},
		{State.Spinbot,"Spinbot"},
		{State.ThirdPerson,"Third Person"},
		{State.NoFreeze,"No Freeze"},
		{State.AntiSpectate,"Anti Spectate"},
		{State.AutoWin,"Auto Win"},
		{State.AspectRatio,"Aspect Ratio ("..tostring(State.AspectRatioValue).."%)"},
		{State.CustomFov,"Custom Fov ("..tostring(State.CustomFovValue)..")"},
		{State.CustomCrosshair,"Custom Crosshair"},
		{State.Hitsounds,State.SoundsType=="Deadsound" and "Deadsounds" or "Hitsounds"},
		{State.WalkSpeed>16,"Walk Speed ("..tostring(State.WalkSpeed)..")"},
		{State.JumpPower>50,"Jump Power ("..tostring(State.JumpPower)..")"},
		{State.FlyEnabled,"Fly"},
		{State.InfiniteJump,"Infinite Jump"},
		{State.NoclipEnabled,"Noclip"}
	}
	for _,entry in ipairs(candidates) do
		if entry[1] then
			table.insert(mods,entry[2])
		end
	end
	table.sort(mods,function(a,b)
		if #a==#b then return a<b end
		return #a>#b
	end)
	return mods
end

local function updateArrayListHud()
	if not State.ArrayList or Unloaded then
		if ArrayListGui.Enabled then ArrayListGui.Enabled=false end
		return
	end
	ArrayListGui.Enabled=true
	local mods=getActiveArrayModules()
	local accent=State.ThemeColor

	for i,name in ipairs(mods) do
		local row=ArrayRows[i]
		if not row then
			local bg=Instance.new("Frame")
			bg.AnchorPoint=Vector2.new(1,0)
			bg.BackgroundColor3=Color3.fromRGB(14,14,17)
			bg.BackgroundTransparency=0.18
			bg.BorderSizePixel=0
			bg.Parent=ArrayContainer

			local bar=Instance.new("Frame")
			bar.AnchorPoint=Vector2.new(1,0)
			bar.Position=UDim2.fromScale(1,0)
			bar.Size=UDim2.new(0,2.5,1,0)
			bar.BorderSizePixel=0
			bar.Parent=bg

			local lbl=Instance.new("TextLabel")
			lbl.BackgroundTransparency=1
			lbl.Position=UDim2.fromOffset(6,0)
			lbl.Size=UDim2.new(1,-12,1,0)
			lbl.Font=Enum.Font.GothamBold
			lbl.TextXAlignment=Enum.TextXAlignment.Right
			lbl.TextSize=12
			lbl.TextStrokeColor3=Color3.new(0,0,0)
			lbl.TextStrokeTransparency=0.35
			lbl.Parent=bg

			row={Bg=bg,Bar=bar,Lbl=lbl}
			ArrayRows[i]=row
		end
		local w=math.max(44,(#name*7)+16)
		row.Bg.Position=UDim2.new(1,0,0,(i-1)*20)
		row.Bg.Size=UDim2.fromOffset(w,19)
		row.Bar.BackgroundColor3=accent
		row.Lbl.Text=name
		row.Lbl.TextColor3=accent
		row.Bg.Visible=true
	end

	for i=#mods+1,#ArrayRows do
		ArrayRows[i].Bg.Visible=false
	end
end

-- China Hat
local ChinaHatPart,ChinaHatMesh,ChinaHatWeld=nil,nil,nil
local function destroyChinaHat()
	if ChinaHatWeld then pcall(function() ChinaHatWeld:Destroy() end) ChinaHatWeld=nil end
	if ChinaHatMesh then pcall(function() ChinaHatMesh:Destroy() end) ChinaHatMesh=nil end
	if ChinaHatPart then pcall(function() ChinaHatPart:Destroy() end) ChinaHatPart=nil end
end

local function updateChinaHat()
	if not State.ChinaHat or Unloaded then
		destroyChinaHat()
		return
	end
	local ch=LocalPlayer.Character
	local head=ch and ch:FindFirstChild("Head")
	if not head then
		destroyChinaHat()
		return
	end

	if not ChinaHatPart or not ChinaHatPart.Parent or ChinaHatPart.Parent~=ch then
		destroyChinaHat()
		local hat=Instance.new("Part")
		hat.Name="Litvin_ChinaHat"
		hat.Anchored=false
		hat.CanCollide=false
		hat.CanQuery=false
		hat.CanTouch=false
		hat.CastShadow=false
		hat.Massless=true
		hat.Material=Enum.Material.Neon
		hat.Size=Vector3.new(1,1,1)
		hat.Parent=ch

		local mesh=Instance.new("SpecialMesh")
		mesh.MeshType=Enum.MeshType.FileMesh
		mesh.MeshId="rbxassetid://1033714"
		mesh.Scale=Vector3.new(2.2,0.92,2.2)
		mesh.Parent=hat

		local weld=Instance.new("Weld")
		weld.Part0=head
		weld.Part1=hat
		weld.C0=CFrame.new(0,0.78,0)
		weld.Parent=hat

		ChinaHatPart=hat
		ChinaHatMesh=mesh
		ChinaHatWeld=weld
	end

	ChinaHatPart.Color=State.ChinaHatColor
	ChinaHatPart.Transparency=math.clamp(State.ChinaHatTransparency/100,0,0.95)
end

-- Trail
local TrailInst,TrailAtt0,TrailAtt1=nil,nil,nil
local function destroyPlayerTrail()
	if TrailInst then pcall(function() TrailInst:Destroy() end) TrailInst=nil end
	if TrailAtt0 then pcall(function() TrailAtt0:Destroy() end) TrailAtt0=nil end
	if TrailAtt1 then pcall(function() TrailAtt1:Destroy() end) TrailAtt1=nil end
end

local function updatePlayerTrail()
	if not State.TrailEnabled or Unloaded then
		destroyPlayerTrail()
		return
	end
	local ch=LocalPlayer.Character
	local hrp=ch and ch:FindFirstChild("HumanoidRootPart")
	if not hrp then
		destroyPlayerTrail()
		return
	end

	if not TrailInst or not TrailInst.Parent or TrailInst.Parent~=hrp then
		destroyPlayerTrail()
		local a0=Instance.new("Attachment")
		a0.Name="Litvin_TrailA0"
		a0.Position=Vector3.new(0,1.2,0)
		a0.Parent=hrp

		local a1=Instance.new("Attachment")
		a1.Name="Litvin_TrailA1"
		a1.Position=Vector3.new(0,-1.2,0)
		a1.Parent=hrp

		local tr=Instance.new("Trail")
		tr.Name="Litvin_Trail"
		tr.Attachment0=a0
		tr.Attachment1=a1
		tr.FaceCamera=true
		tr.LightEmission=0.85
		tr.Lifetime=0.8
		tr.MinLength=0.05
		tr.Transparency=NumberSequence.new({
			NumberSequenceKeypoint.new(0,0.1),
			NumberSequenceKeypoint.new(0.7,0.55),
			NumberSequenceKeypoint.new(1,1)
		})
		tr.WidthScale=NumberSequence.new({
			NumberSequenceKeypoint.new(0,1),
			NumberSequenceKeypoint.new(1,0.15)
		})
		tr.Parent=hrp

		TrailAtt0=a0
		TrailAtt1=a1
		TrailInst=tr
	end

	TrailInst.Color=ColorSequence.new(State.TrailColor)
	TrailInst.Enabled=true
end

-- Landing Circle
local LandingRP=RaycastParams.new()
LandingRP.FilterType=Enum.RaycastFilterType.Exclude
LandingRP.IgnoreWater=true

local function spawnLandingCircle(footPos)
	if not State.LandingCircle or Unloaded then return end
	local ch=LocalPlayer.Character
	local filter={}
	if ch then table.insert(filter,ch) end
	if workspace.CurrentCamera then table.insert(filter,workspace.CurrentCamera) end
	LandingRP.FilterDescendantsInstances=filter

	local res=workspace:Raycast(footPos+Vector3.new(0,1.5,0),Vector3.new(0,-8,0),LandingRP)
	local groundPos=res and (res.Position+Vector3.new(0,0.03,0)) or (footPos-Vector3.new(0,2.95,0))

	local holder=Instance.new("Folder")
	holder.Name="Litvin_ShitaroRing"
	holder.Parent=workspace.CurrentCamera or workspace

	local segments={}
	local segCount=32
	local col=State.LandingCircleColor
	for i=1,segCount do
		local seg=Instance.new("Part")
		seg.Anchored=true
		seg.CanCollide=false
		seg.CanQuery=false
		seg.CanTouch=false
		seg.CastShadow=false
		seg.Material=Enum.Material.Neon
		seg.Color=col
		seg.Transparency=0.05
		seg.Size=Vector3.new(0.08,0.025,0.06)
		seg.Parent=holder
		segments[i]=seg
	end

	task.spawn(function()
		local startT=tick()
		local duration=0.58
		local rStart,rEnd=0.35,3.2
		while not Unloaded and holder and holder.Parent do
			local alpha=math.clamp((tick()-startT)/duration,0,1)
			local ease=1-((1-alpha)*(1-alpha))
			local radius=rStart+(rEnd-rStart)*ease
			local segLen=(2*math.pi*radius/segCount)*1.08
			local trans=0.05+(0.95*alpha)

			for i=1,segCount do
				local ang=(i/segCount)*(math.pi*2)
				local p=groundPos+Vector3.new(math.cos(ang)*radius,0,math.sin(ang)*radius)
				local seg=segments[i]
				seg.Size=Vector3.new(segLen,0.025,0.055)
				seg.CFrame=CFrame.new(p)*CFrame.Angles(0,-ang+(math.pi*0.5),0)
				seg.Transparency=trans
			end

			if alpha>=1 then break end
			RunService.RenderStepped:Wait()
		end
		if holder and holder.Parent then pcall(holder.Destroy,holder) end
	end)
end

-- Self Chams System
local OrigSelfPartProps=setmetatable({},{__mode="k"})

local function clearSelfChams()
	for part,props in pairs(OrigSelfPartProps) do
		if part and part.Parent and part:IsA("BasePart") then
			pcall(function()
				part.Material=props.Material
				part.Color=props.Color
			end)
		end
	end
	table.clear(OrigSelfPartProps)
end

local function updateSelfChams()
	if not State.SelfChams or Unloaded then
		clearSelfChams()
		return
	end
	local ch=LocalPlayer.Character
	local cam=workspace.CurrentCamera
	local style=State.SelfChamsStyle
	local col=State.SelfChamsColor
	local targetMat=(style=="Neon" and Enum.Material.Neon) or (style=="Glass" and Enum.Material.Glass) or Enum.Material.ForceField

	local roots={}
	if ch then table.insert(roots,ch) end
	if cam then
		local arms=cam:FindFirstChild("Arms") or cam:FindFirstChild("Viewmodel")
		if arms then table.insert(roots,arms) end
	end
	for _,root in ipairs(roots) do
		for _,d in ipairs(root:GetDescendants()) do
			if d:IsA("BasePart") and d.Name~="HumanoidRootPart" and d.Name~="Litvin_ChinaHat" and d.Transparency<0.95 then
				if OrigSelfPartProps[d]==nil then
					OrigSelfPartProps[d]={Material=d.Material,Color=d.Color}
				end
				d.Material=targetMat
				d.Color=col
			end
		end
	end
end

-- Third Person Camera System
local OrigCamMode=LocalPlayer.CameraMode
local OrigCamMin=LocalPlayer.CameraMinZoomDistance
local OrigCamMax=LocalPlayer.CameraMaxZoomDistance
local OrigCharTrans=setmetatable({},{__mode="k"})

local function setLocalCharacterVisible(show)
	local ch=LocalPlayer.Character
	if not ch then return end
	for _,d in ipairs(ch:GetDescendants()) do
		if d:IsA("BasePart") and d.Name~="HumanoidRootPart" then
			if show then
				if OrigCharTrans[d]==nil then OrigCharTrans[d]=d.LocalTransparencyModifier end
				d.LocalTransparencyModifier=0
			elseif OrigCharTrans[d]~=nil then
				d.LocalTransparencyModifier=OrigCharTrans[d]
			end
		end
	end
	if not show then table.clear(OrigCharTrans) end
end

local function applyThirdPerson(enabled)
	State.ThirdPerson=enabled
	pcall(function() RunService:UnbindFromRenderStep("Litvin_ThirdPersonCam") end)
	local ch=LocalPlayer.Character
	local hum=ch and ch:FindFirstChildOfClass("Humanoid")
	local cam=workspace.CurrentCamera
	if enabled then
		OrigCamMode=LocalPlayer.CameraMode
		OrigCamMin=LocalPlayer.CameraMinZoomDistance
		OrigCamMax=LocalPlayer.CameraMaxZoomDistance
		pcall(function()
			LocalPlayer.CameraMode=Enum.CameraMode.Classic
			LocalPlayer.CameraMinZoomDistance=10
			LocalPlayer.CameraMaxZoomDistance=14
		end)
		setLocalCharacterVisible(true)
		RunService:BindToRenderStep("Litvin_ThirdPersonCam",Enum.RenderPriority.Camera.Value+2,function()
			if Unloaded or not State.ThirdPerson then return end
			pcall(function()
				if LocalPlayer.CameraMode~=Enum.CameraMode.Classic then
					LocalPlayer.CameraMode=Enum.CameraMode.Classic
				end
				if LocalPlayer.CameraMinZoomDistance<9 then
					LocalPlayer.CameraMinZoomDistance=10
					LocalPlayer.CameraMaxZoomDistance=14
				end
			end)
			setLocalCharacterVisible(true)
		end)
	else
		pcall(function()
			LocalPlayer.CameraMode=OrigCamMode
			LocalPlayer.CameraMinZoomDistance=OrigCamMin
			LocalPlayer.CameraMaxZoomDistance=OrigCamMax
			if cam then
				cam.CameraType=Enum.CameraType.Custom
				if hum then cam.CameraSubject=hum end
			end
			if hum then
				hum.PlatformStand=false
				hum.AutoRotate=true
				if hum.Health>0 then
					hum:ChangeState(Enum.HumanoidStateType.Running)
				end
			end
		end)
		setLocalCharacterVisible(false)
	end
end

-- Esp Box GUI
if guiParent:FindFirstChild("Litvin_EspBoxGui") then guiParent.Litvin_EspBoxGui:Destroy() end
local EspBoxGui=Instance.new("ScreenGui")
EspBoxGui.Name="Litvin_EspBoxGui"
EspBoxGui.IgnoreGuiInset=true
EspBoxGui.ResetOnSpawn=false
EspBoxGui.DisplayOrder=999996
EspBoxGui.Enabled=false
EspBoxGui.Parent=guiParent

local EspBoxPool={}
local function removeEspBoxForPlayer(plr)
	local item=EspBoxPool[plr]
	if item then
		pcall(function() if item.Root then item.Root:Destroy() end end)
		EspBoxPool[plr]=nil
	end
end

local function ensureEspBoxForPlayer(plr)
	local item=EspBoxPool[plr]
	if item and item.Root and item.Root.Parent then return item end

	local root=Instance.new("Frame")
	root.Name="LV_Esp_"..plr.Name
	root.BackgroundTransparency=1
	root.Size=UDim2.fromScale(1,1)
	root.Visible=false
	root.Parent=EspBoxGui

	local box=Instance.new("Frame")
	box.BackgroundColor3=State.EspBoxColor
	box.BackgroundTransparency=0.84
	box.BorderSizePixel=0
	box.Parent=root
	local boxStroke=Instance.new("UIStroke",box)
	boxStroke.Color=State.EspBoxColor
	boxStroke.Thickness=1.5
	boxStroke.Transparency=0.05

	local hpBg=Instance.new("Frame")
	hpBg.BackgroundColor3=Color3.fromRGB(14,14,17)
	hpBg.BackgroundTransparency=0.15
	hpBg.BorderSizePixel=0
	hpBg.Parent=root
	local hpStroke=Instance.new("UIStroke",hpBg)
	hpStroke.Color=Color3.new(0,0,0)
	hpStroke.Thickness=1

	local hpFill=Instance.new("Frame")
	hpFill.AnchorPoint=Vector2.new(0,1)
	hpFill.Position=UDim2.fromScale(0,1)
	hpFill.Size=UDim2.fromScale(1,1)
	hpFill.BackgroundColor3=Color3.fromRGB(55,235,95)
	hpFill.BorderSizePixel=0
	hpFill.Parent=hpBg

	local nameLbl=Instance.new("TextLabel")
	nameLbl.BackgroundTransparency=1
	nameLbl.AnchorPoint=Vector2.new(0.5,1)
	nameLbl.Size=UDim2.fromOffset(220,15)
	nameLbl.Font=Enum.Font.GothamBold
	nameLbl.Text=plr.Name
	nameLbl.TextColor3=State.TextEspColor
	nameLbl.TextStrokeColor3=Color3.new(0,0,0)
	nameLbl.TextStrokeTransparency=0.12
	nameLbl.TextSize=12
	nameLbl.Parent=root

	local infoLbl=Instance.new("TextLabel")
	infoLbl.BackgroundTransparency=1
	infoLbl.AnchorPoint=Vector2.new(0.5,0)
	infoLbl.Size=UDim2.fromOffset(250,14)
	infoLbl.Font=Enum.Font.GothamMedium
	infoLbl.Text="100 HP | 0m"
	infoLbl.TextColor3=State.TextEspColor
	infoLbl.TextStrokeColor3=Color3.new(0,0,0)
	infoLbl.TextStrokeTransparency=0.12
	infoLbl.TextSize=11
	infoLbl.Parent=root

	item={Root=root,Box=box,BoxStroke=boxStroke,HpBg=hpBg,HpFill=hpFill,NameLbl=nameLbl,InfoLbl=infoLbl}
	EspBoxPool[plr]=item
	return item
end

local function cleanWeaponTitle(raw)
	if type(raw)~="string" then return nil end
	local s=raw:gsub("^Weapon_",""):gsub("^Tool_",""):gsub("^Gun_",""):gsub("^%s+",""):gsub("%s+$","")
	if #s==0 or #s>28 then return nil end
	return DefusalWeapons[s:lower()] or s
end

local function getEquippedWeaponName(plr,char)
	for _,container in ipairs({char,plr,plr:FindFirstChild("Status"),plr:FindFirstChild("Data")}) do
		if container then
			for _,valName in ipairs({"EquippedTool","Equipped","Weapon","CurrentWeapon","CurrentGun","ActiveWeapon","Primary","Secondary"}) do
				local obj=container:FindFirstChild(valName)
				if obj then
					if obj:IsA("StringValue") and #obj.Value>0 then
						local t=cleanWeaponTitle(obj.Value)
						if t then return t end
					elseif obj:IsA("ObjectValue") and obj.Value then
						local t=cleanWeaponTitle(obj.Value.Name)
						if t then return t end
					end
				end
			end
		end
	end
	for _,attrName in ipairs({"Weapon","EquippedWeapon","CurrentWeapon","CurrentGun","Equipped","ActiveWeapon"}) do
		local attr=char:GetAttribute(attrName) or plr:GetAttribute(attrName)
		if type(attr)=="string" and #attr>0 then
			local t=cleanWeaponTitle(attr)
			if t then return t end
		end
	end
	local tool=char:FindFirstChildOfClass("Tool")
	if tool and #tool.Name>0 then
		local t=cleanWeaponTitle(tool.Name)
		if t then return t end
	end
	for _,desc in ipairs(char:GetDescendants()) do
		if (desc:IsA("Model") or desc:IsA("Tool")) and desc~=char and not desc:FindFirstChildOfClass("Humanoid") then
			local nl=desc.Name:lower()
			if nl~="fakehead" and nl~="headhitbox" and nl~="hitbox" and not nl:find("accessory") and not nl:find("hat") then
				if DefusalWeapons[nl] then return DefusalWeapons[nl] end
				if desc:FindFirstChild("Handle") or desc:FindFirstChild("Muzzle") or desc:FindFirstChild("Barrel") or desc:FindFirstChild("Tip") or desc:FindFirstChild("Gun") or desc:FindFirstChild("Receiver") or desc:FindFirstChild("Slide") or desc:FindFirstChild("Magazine") then
					local t=cleanWeaponTitle(desc.Name)
					if t then return t end
				end
			end
		end
	end
	return nil
end

local function updateEspBoxes()
	if not State.EspBox or Unloaded then
		EspBoxGui.Enabled=false
		for _,item in pairs(EspBoxPool) do
			if item.Root then item.Root.Visible=false end
		end
		return
	end
	EspBoxGui.Enabled=true
	local cam=workspace.CurrentCamera
	if not cam then return end
	local myCh=LocalPlayer.Character
	local myRoot=myCh and (myCh:FindFirstChild("HumanoidRootPart") or myCh:FindFirstChild("Head"))
	local refPos=myRoot and myRoot.Position or cam.CFrame.Position

	for _,plr in ipairs(Players:GetPlayers()) do
		if plr~=LocalPlayer then
			local ch=plr.Character
			local hrp=ch and (ch:FindFirstChild("HumanoidRootPart") or ch:FindFirstChild("Torso") or ch:FindFirstChild("UpperTorso"))
			local head=ch and ch:FindFirstChild("Head")
			local hum=ch and ch:FindFirstChildOfClass("Humanoid")
			local rawHp,maxHp=getRealPlayerHealth(plr,ch,hum)
			local skipTeam=State.EspTeamCheck and isSameTeam(plr,LocalPlayer)
			local item=EspBoxPool[plr]

			if not ch or not hrp or not hum or rawHp<=0 or skipTeam then
				if item and item.Root then item.Root.Visible=false end
			else
				local topWorld=head and (head.Position+Vector3.new(0,0.75,0)) or (hrp.Position+Vector3.new(0,2.65,0))
				local botWorld=hrp.Position-Vector3.new(0,3.05,0)
				local topPos,onTop=cam:WorldToViewportPoint(topWorld)
				local botPos,onBot=cam:WorldToViewportPoint(botWorld)

				if (onTop or onBot) and topPos.Z>0.1 and botPos.Z>0.1 then
					item=ensureEspBoxForPlayer(plr)
					local boxH=math.max(14,math.abs(botPos.Y-topPos.Y))
					local boxW=math.max(9,boxH*0.56)
					local centerX=(topPos.X+botPos.X)*0.5
					local boxX=centerX-(boxW*0.5)
					local boxY=math.min(topPos.Y,botPos.Y)

					item.Box.Position=UDim2.fromOffset(boxX,boxY)
					item.Box.Size=UDim2.fromOffset(boxW,boxH)
					item.Box.BackgroundColor3=State.EspBoxColor
					item.BoxStroke.Color=State.EspBoxColor

					local hp=math.max(0,math.floor(rawHp+0.5))
					local hpPct=math.clamp(rawHp/math.max(1,maxHp),0,1)
					if State.ShowHpEsp then
						item.HpBg.Visible=true
						item.HpBg.Position=UDim2.fromOffset(boxX-6,boxY)
						item.HpBg.Size=UDim2.fromOffset(3,boxH)
						item.HpFill.Size=UDim2.fromScale(1,hpPct)
						item.HpFill.BackgroundColor3=Color3.fromHSV(hpPct*0.33,0.88,0.95)
					else
						item.HpBg.Visible=false
					end

					if State.ShowNicknameEsp then
						item.NameLbl.Visible=true
						item.NameLbl.Position=UDim2.fromOffset(centerX,boxY-3)
						item.NameLbl.Text=plr.Name
						item.NameLbl.TextColor3=State.TextEspColor
					else
						item.NameLbl.Visible=false
					end

					local infoParts={}
					if State.ShowHpEsp then
						table.insert(infoParts,string.format("%d HP",hp))
					end
					if State.ShowGunEsp then
						local wep=getEquippedWeaponName(plr,ch)
						if wep then table.insert(infoParts,wep) end
					end
					if State.ShowDistanceEsp then
						local dist=math.floor((hrp.Position-refPos).Magnitude+0.5)
						table.insert(infoParts,string.format("%dm",dist))
					end

					if #infoParts>0 then
						item.InfoLbl.Position=UDim2.fromOffset(centerX,boxY+boxH+3)
						item.InfoLbl.Text=table.concat(infoParts," | ")
						item.InfoLbl.TextColor3=State.TextEspColor
						item.InfoLbl.Visible=true
					else
						item.InfoLbl.Visible=false
					end

					item.Root.Visible=true
				else
					if item and item.Root then item.Root.Visible=false end
				end
			end
		end
	end
end

-- Custom Crosshair
if guiParent:FindFirstChild("Litvin_CustomCrosshairGui") then guiParent.Litvin_CustomCrosshairGui:Destroy() end
local CustomCrosshairGui=Instance.new("ScreenGui")
CustomCrosshairGui.Name="Litvin_CustomCrosshairGui"
CustomCrosshairGui.IgnoreGuiInset=true
CustomCrosshairGui.ResetOnSpawn=false
CustomCrosshairGui.DisplayOrder=999999
CustomCrosshairGui.Enabled=false
CustomCrosshairGui.Parent=guiParent

local CustomChHolder=Instance.new("Frame")
CustomChHolder.AnchorPoint=Vector2.new(0.5,0.5)
CustomChHolder.Position=UDim2.fromScale(0.5,0.5)
CustomChHolder.Size=UDim2.fromOffset(44,44)
CustomChHolder.BackgroundTransparency=1
CustomChHolder.Parent=CustomCrosshairGui

local CustomChLines={}
local function makeCustomChLine(anchor,pos)
	local line=Instance.new("Frame")
	line.AnchorPoint=anchor
	line.Position=pos
	line.BackgroundColor3=State.CustomChColor
	line.BorderSizePixel=0
	line.Parent=CustomChHolder
	Instance.new("UICorner",line).CornerRadius=UDim.new(1,0)
	local st=Instance.new("UIStroke",line)
	st.Color=Color3.fromRGB(12,12,14)
	st.Thickness=1.1
	table.insert(CustomChLines,line)
	return line
end

local CLineTop=makeCustomChLine(Vector2.new(0.5,1),UDim2.new(0.5,0,0.5,-5))
local CLineBottom=makeCustomChLine(Vector2.new(0.5,0),UDim2.new(0.5,0,0.5,5))
local CLineLeft=makeCustomChLine(Vector2.new(1,0.5),UDim2.new(0.5,-5,0.5,0))
local CLineRight=makeCustomChLine(Vector2.new(0,0.5),UDim2.new(0.5,5,0.5,0))

local function updateCustomCrosshairStyle()
	local th=State.CustomChThick
	local len=State.CustomChSize
	local gap=math.max(3,math.floor(len*0.38))
	local holderSize=(len+gap)*2+10
	CustomChHolder.Size=UDim2.fromOffset(holderSize,holderSize)
	CLineTop.Position=UDim2.new(0.5,0,0.5,-gap)
	CLineBottom.Position=UDim2.new(0.5,0,0.5,gap)
	CLineLeft.Position=UDim2.new(0.5,-gap,0.5,0)
	CLineRight.Position=UDim2.new(0.5,gap,0.5,0)
	CLineTop.Size=UDim2.fromOffset(th,len)
	CLineBottom.Size=UDim2.fromOffset(th,len)
	CLineLeft.Size=UDim2.fromOffset(len,th)
	CLineRight.Size=UDim2.fromOffset(len,th)
	for _,line in ipairs(CustomChLines) do line.BackgroundColor3=State.CustomChColor end
end
updateCustomCrosshairStyle()

local HiddenRivalsCrosshairs=setmetatable({},{__mode="k"})
local function isRivalsCrosshairGui(obj)
	if not obj:IsA("GuiObject") then return false end
	if obj:IsDescendantOf(guiParent) then return false end
	local cur=obj
	while cur and cur~=game do
		local n=cur.Name:lower()
		if n:find("crosshair") or n:find("reticle") or n:find("hitmarker") then
			return true
		end
		cur=cur.Parent
	end
	return false
end

local function setGameCrosshairHidden(hide)
	pcall(function()
		local pg=LocalPlayer:FindFirstChildOfClass("PlayerGui")
		if not pg then return end
		if hide then
			for _,d in ipairs(pg:GetDescendants()) do
				if d:IsA("GuiObject") and isRivalsCrosshairGui(d) then
					if HiddenRivalsCrosshairs[d]==nil then
						HiddenRivalsCrosshairs[d]=d.Visible
					end
					d.Visible=false
				end
			end
		else
			for obj,wasVis in pairs(HiddenRivalsCrosshairs) do
				if obj and obj.Parent then
					obj.Visible=wasVis
				end
			end
			table.clear(HiddenRivalsCrosshairs)
		end
	end)
end

local function applyCustomCrosshair(enabled)
	State.CustomCrosshair=enabled
	CustomCrosshairGui.Enabled=enabled
	setGameCrosshairHidden(enabled)
	if not enabled then
		CustomChHolder.Rotation=0
	end
end

task.spawn(function()
	local pg=LocalPlayer:WaitForChild("PlayerGui",10)
	if pg and not Unloaded then
		trackConn(pg.DescendantAdded:Connect(function(d)
			if State.CustomCrosshair and not Unloaded and d:IsA("GuiObject") and isRivalsCrosshairGui(d) then
				if HiddenRivalsCrosshairs[d]==nil then HiddenRivalsCrosshairs[d]=d.Visible end
				d.Visible=false
			end
		end))
	end
end)

-- Aimbot Circle GUI
if guiParent:FindFirstChild("Litvin_SilentCircleGui") then guiParent.Litvin_SilentCircleGui:Destroy() end
local CircleGui=Instance.new("ScreenGui")
CircleGui.Name="Litvin_SilentCircleGui"
CircleGui.IgnoreGuiInset=true
CircleGui.ResetOnSpawn=false
CircleGui.DisplayOrder=999999
CircleGui.Enabled=false
CircleGui.Parent=guiParent

local OuterCircle=Instance.new("Frame")
OuterCircle.AnchorPoint=Vector2.new(0.5,0.5)
OuterCircle.Position=UDim2.fromScale(0.5,0.5)
OuterCircle.Size=UDim2.fromOffset(State.CircleRadius*2,State.CircleRadius*2)
OuterCircle.BackgroundColor3=State.CircleColor
OuterCircle.BackgroundTransparency=1-(State.CircleFill/100)
OuterCircle.BorderSizePixel=0
OuterCircle.Parent=CircleGui
Instance.new("UICorner",OuterCircle).CornerRadius=UDim.new(1,0)

local OuterStroke=Instance.new("UIStroke",OuterCircle)
OuterStroke.Color=State.CircleColor
OuterStroke.Thickness=1.7
OuterStroke.Transparency=0.18

local function updateCircleVisual()
	local r=State.CircleRadius
	OuterCircle.Size=UDim2.fromOffset(r*2,r*2)
	OuterCircle.BackgroundColor3=State.CircleColor
	OuterCircle.BackgroundTransparency=1-(math.clamp(State.CircleFill,0,100)/100)
	OuterStroke.Color=State.CircleColor
end
updateCircleVisual()

-- Lines
if guiParent:FindFirstChild("Litvin_LinesGui") then guiParent.Litvin_LinesGui:Destroy() end
local LinesGui=Instance.new("ScreenGui")
LinesGui.Name="Litvin_LinesGui"
LinesGui.IgnoreGuiInset=true
LinesGui.ResetOnSpawn=false
LinesGui.DisplayOrder=999997
LinesGui.Enabled=false
LinesGui.Parent=guiParent

local PlayerLines={}
local function removeLineForPlayer(plr)
	local fr=PlayerLines[plr]
	if fr then
		pcall(function() fr:Destroy() end)
		PlayerLines[plr]=nil
	end
end

local function ensureLineForPlayer(plr)
	local fr=PlayerLines[plr]
	if fr and fr.Parent then return fr end
	fr=Instance.new("Frame")
	fr.Name="LV_Line_"..plr.Name
	fr.AnchorPoint=Vector2.new(0.5,0.5)
	fr.BorderSizePixel=0
	fr.BackgroundColor3=State.LinesColor
	fr.BackgroundTransparency=0.15
	fr.Visible=false
	fr.Parent=LinesGui
	PlayerLines[plr]=fr
	return fr
end

local function updatePlayerLines()
	if not State.Lines or Unloaded then
		LinesGui.Enabled=false
		for plr,_ in pairs(PlayerLines) do removeLineForPlayer(plr) end
		return
	end
	LinesGui.Enabled=true
	local cam=workspace.CurrentCamera
	if not cam then return end
	local vp=cam.ViewportSize
	if vp.X<=0 or vp.Y<=0 then return end
	local origin=Vector2.new(vp.X*0.5,vp.Y)

	local myCh=LocalPlayer.Character
	local myRoot=myCh and (myCh:FindFirstChild("HumanoidRootPart") or myCh:FindFirstChild("Head"))
	local refPos=myRoot and myRoot.Position or cam.CFrame.Position
	local maxDist=State.LinesDistance

	for _,plr in ipairs(Players:GetPlayers()) do
		if plr~=LocalPlayer then
			local ch=plr.Character
			local hrp=ch and (ch:FindFirstChild("HumanoidRootPart") or ch:FindFirstChild("Torso") or ch:FindFirstChild("UpperTorso") or ch:FindFirstChild("Head"))
			local hum=ch and ch:FindFirstChildOfClass("Humanoid")
			local rawHp=getRealPlayerHealth(plr,ch,hum)
			local skipTeam=State.EspTeamCheck and isSameTeam(plr,LocalPlayer)
			local dist=hrp and (hrp.Position-refPos).Magnitude or math.huge
			if not ch or not hrp or rawHp<=0 or skipTeam or dist>maxDist then
				removeLineForPlayer(plr)
			else
				local sp=cam:WorldToViewportPoint(hrp.Position)
				local target2D
				if sp.Z>0 then
					target2D=Vector2.new(sp.X,sp.Y)
				else
					local invX=vp.X-sp.X
					local invY=vp.Y-sp.Y
					local dir=Vector2.new(invX,invY)-origin
					if dir.Magnitude<0.01 then dir=Vector2.new(0,-1) end
					target2D=origin+dir.Unit*math.max(vp.X,vp.Y)
				end
				local fr=ensureLineForPlayer(plr)
				local diff=target2D-origin
				local len=diff.Magnitude
				local mid=(origin+target2D)*0.5
				fr.Position=UDim2.fromOffset(mid.X,mid.Y)
				fr.Size=UDim2.fromOffset(len,1.8)
				fr.Rotation=math.deg(math.atan2(diff.Y,diff.X))
				fr.BackgroundColor3=State.LinesColor
				fr.Visible=(len>1)
			end
		end
	end
end

-- Player Movement (Walk Speed, Fixed Jump Power, Fly, Infinite Jump, Noclip)
local NoclipOrigCollide=setmetatable({},{__mode="k"})
local wasNoclipActive,wasFlyingActive=false,false
local NoclipTargetNames={
	Head=true,Torso=true,UpperTorso=true,LowerTorso=true,
	LeftArm=true,RightArm=true,LeftLeg=true,RightLeg=true,
	LeftUpperArm=true,LeftLowerArm=true,LeftHand=true,
	RightUpperArm=true,RightLowerArm=true,RightHand=true,
	LeftUpperLeg=true,LeftLowerLeg=true,LeftFoot=true,
	RightUpperLeg=true,RightLowerLeg=true,RightFoot=true
}

local function restoreNoclipParts()
	for pt,orig in pairs(NoclipOrigCollide) do
		if pt and pt.Parent and pt:IsA("BasePart") then
			pcall(function() pt.CanCollide=orig end)
		end
	end
	table.clear(NoclipOrigCollide)
end

local function applyFlyState(enabled)
	State.FlyEnabled=enabled
	local ch=LocalPlayer.Character
	local hum=ch and ch:FindFirstChildOfClass("Humanoid")
	local hrp=ch and ch:FindFirstChild("HumanoidRootPart")
	if enabled then
		wasFlyingActive=true
		if hrp then
			pcall(function()
				hrp.AssemblyLinearVelocity=Vector3.zero
				hrp.AssemblyAngularVelocity=Vector3.zero
			end)
		end
		if hum and hum.Health>0 and not (hrp and hrp.Anchored) then
			pcall(function() hum.PlatformStand=true end)
		end
	else
		if wasFlyingActive then
			wasFlyingActive=false
			if hrp then
				pcall(function()
					hrp.AssemblyLinearVelocity=Vector3.zero
					hrp.AssemblyAngularVelocity=Vector3.zero
				end)
			end
			if hum then
				pcall(function()
					hum.PlatformStand=false
					hum:ChangeState(Enum.HumanoidStateType.GettingUp)
				end)
			end
		end
	end
end

local function applyNoclipState(enabled)
	State.NoclipEnabled=enabled
	pcall(function() RunService:UnbindFromRenderStep("Litvin_NoclipCamSync") end)
	if enabled then
		wasNoclipActive=true
		RunService:BindToRenderStep("Litvin_NoclipCamSync",Enum.RenderPriority.Camera.Value+1,function()
			if Unloaded or not State.NoclipEnabled then return end
			local ch=LocalPlayer.Character
			local cam=workspace.CurrentCamera
			if ch and cam then
				local head=ch:FindFirstChild("Head")
				local hum=ch:FindFirstChildOfClass("Humanoid")
				if hum and cam.CameraSubject~=hum then
					cam.CameraSubject=hum
				end
				if head and not State.ThirdPerson and LocalPlayer.CameraMode==Enum.CameraMode.LockFirstPerson then
					local rot=cam.CFrame-cam.CFrame.Position
					cam.CFrame=CFrame.new(head.Position)*rot
				end
			end
		end)
	elseif wasNoclipActive then
		wasNoclipActive=false
		restoreNoclipParts()
	end
end

local function applyWalkAndJumpStats(char)
	local ch=char or LocalPlayer.Character
	if not ch then return end
	local hum=ch:FindFirstChildOfClass("Humanoid")
	local hrp=ch:FindFirstChild("HumanoidRootPart")
	if not hum or hum.Health<=0 then return end
	if hrp and hrp.Anchored and not State.NoFreeze then return end
	pcall(function()
		if hum.WalkSpeed>0.1 or State.WalkSpeed~=16 or State.NoFreeze then
			if not (hum.WalkSpeed<=0.1 and State.WalkSpeed==16 and not State.NoFreeze) then
				hum.WalkSpeed=State.WalkSpeed
			end
		end
		hum.UseJumpPower=true
		hum.JumpPower=State.JumpPower
		hum.JumpHeight=math.max(1,State.JumpPower*0.144)
	end)
end

local LastJumpBoostClock=0
local function applyJumpVelocityBoost(ch)
	if Unloaded or State.JumpPower<=50 then return end
	local now=tick()
	if (now-LastJumpBoostClock)<0.12 then return end
	LastJumpBoostClock=now
	local hrp=ch and ch:FindFirstChild("HumanoidRootPart")
	if hrp and not hrp.Anchored then
		task.defer(function()
			if hrp and hrp.Parent then
				local v=hrp.AssemblyLinearVelocity
				if v.Y<State.JumpPower then
					hrp.AssemblyLinearVelocity=Vector3.new(v.X,State.JumpPower,v.Z)
				end
			end
		end)
	end
end

trackConn(UserInputService.JumpRequest:Connect(function()
	if Unloaded then return end
	local ch=LocalPlayer.Character
	local hum=ch and ch:FindFirstChildOfClass("Humanoid")
	local hrp=ch and ch:FindFirstChild("HumanoidRootPart")
	if not hum or hum.Health<=0 then return end
	if State.InfiniteJump then
		pcall(function()
			hum:ChangeState(Enum.HumanoidStateType.Jumping)
			if hrp then
				local jumpVel=math.max(State.JumpPower,50)
				hrp.AssemblyLinearVelocity=Vector3.new(hrp.AssemblyLinearVelocity.X,math.max(hrp.AssemblyLinearVelocity.Y,jumpVel),hrp.AssemblyLinearVelocity.Z)
			end
		end)
	elseif State.JumpPower>50 and hum.FloorMaterial~=Enum.Material.Air then
		applyJumpVelocityBoost(ch)
	end
end))

trackConn(RunService.Stepped:Connect(function()
	if Unloaded then return end
	local ch=LocalPlayer.Character
	if State.NoclipEnabled and ch then
		wasNoclipActive=true
		for _,d in ipairs(ch:GetChildren()) do
			if d:IsA("BasePart") and (NoclipTargetNames[d.Name] or d.Name=="HumanoidRootPart") then
				if NoclipOrigCollide[d]==nil then
					NoclipOrigCollide[d]=d.CanCollide
				end
				if d.CanCollide then
					d.CanCollide=false
				end
			end
		end
	elseif wasNoclipActive then
		wasNoclipActive=false
		restoreNoclipParts()
	end
end))

-- Combat (Aimbot + Aimbot Team Check + Wall Check) & Reliable Self Hitsounds/Deadsounds
local CurrentTarget,CurrentTargetPart,CurrentTargetDist=nil,nil,0
local aimbotThread,autoWinThread,hitRollSuccess,lastHitRollClock,lastRolledTarget,lastWeaponFireClock,lastHitsoundClock=nil,nil,true,0,nil,0,0
local isFiringInput=false
local lastDamagedByMe={}

local WallCheckRP=RaycastParams.new()
WallCheckRP.FilterType=Enum.RaycastFilterType.Exclude
WallCheckRP.IgnoreWater=true

local function isTargetVisible(origin,targetPart,localChar,targetChar,cam)
	local filter={}
	if localChar then table.insert(filter,localChar) end
	if cam then table.insert(filter,cam) end
	for _,ignName in ipairs({"Ray_Ignore","RayIgnore","Ignore","Debris","Bullets","Effects"}) do
		local f=workspace:FindFirstChild(ignName)
		if f then table.insert(filter,f) end
	end
	WallCheckRP.FilterDescendantsInstances=filter
	local curOrigin=origin
	for _=1,4 do
		local dir=targetPart.Position-curOrigin
		if dir.Magnitude<0.05 then return true end
		local res=workspace:Raycast(curOrigin,dir,WallCheckRP)
		if not res then return true end
		local hit=res.Instance
		if not hit then return true end
		if targetChar and hit:IsDescendantOf(targetChar) then return true end
		if (hit.Transparency>=0.9 and not hit.CanCollide) or hit.Name=="Clip" or hit.Name=="Glass" then
			table.insert(filter,hit)
			WallCheckRP.FilterDescendantsInstances=filter
			curOrigin=res.Position+(dir.Unit*0.05)
		else
			return false
		end
	end
	return false
end

local function evaluateHitChance(forceRoll)
	if State.HitChance>=100 then hitRollSuccess=true return true end
	if State.HitChance<=0 then hitRollSuccess=false return false end
	local now=tick()
	if forceRoll or (now-lastHitRollClock)>=0.28 then
		lastHitRollClock=now
		hitRollSuccess=(math.random(1,100)<=State.HitChance)
	end
	return hitRollSuccess
end

local function getClosestPlayer(ignoreCircle,ignoreWalls)
	local cam=workspace.CurrentCamera
	local c=LocalPlayer.Character
	local h=c and c:FindFirstChild("HumanoidRootPart")
	if not h or not cam then return nil,nil,nil,0 end
	local camOrigin=cam.CFrame.Position
	local vpCenter=Vector2.new(cam.ViewportSize.X*0.5,cam.ViewportSize.Y*0.5)
	local cl,cd,cp,cpart=nil,math.huge,nil,nil
	for _,p in ipairs(Players:GetPlayers()) do
		if p==LocalPlayer then continue end
		if State.SilentTeamCheck and isSameTeam(p,LocalPlayer) then continue end
		local oc=p.Character
		if not oc then continue end
		local hu=oc:FindFirstChildOfClass("Humanoid")
		local rawHp=getRealPlayerHealth(p,oc,hu)
		if not hu or rawHp<=0 then continue end
		local oh=oc:FindFirstChild("HumanoidRootPart")
		local targetPart=(State.SilentMode=="Torso") and (oc:FindFirstChild("UpperTorso") or oc:FindFirstChild("Torso") or oh) or oc:FindFirstChild("Head")
		if not oh or not targetPart then continue end
		if not ignoreCircle then
			local hp,on=cam:WorldToViewportPoint(targetPart.Position)
			if not on or hp.Z<0.1 then continue end
			if (Vector2.new(hp.X,hp.Y)-vpCenter).Magnitude>State.CircleRadius then continue end
		end
		local d=(oh.Position-h.Position).Magnitude
		if d<cd and d<1200 then
			if not ignoreWalls and not isTargetVisible(camOrigin,targetPart,c,oc,cam) then continue end
			cd,cl,cp,cpart=d,p,targetPart.Position,targetPart
		end
	end
	return cl,cp,cpart,cd
end

trackConn(UserInputService.InputBegan:Connect(function(inp,gp)
	if inp.UserInputType==Enum.UserInputType.MouseButton1 or inp.UserInputType==Enum.UserInputType.Touch then
		evaluateHitChance(true)
		if not gp then
			isFiringInput=true
			lastWeaponFireClock=tick()
		end
	end
end))

trackConn(UserInputService.InputEnded:Connect(function(inp)
	if inp.UserInputType==Enum.UserInputType.MouseButton1 or inp.UserInputType==Enum.UserInputType.Touch then
		isFiringInput=false
	end
end))

local LocalToolConns={}
local function bindLocalToolAttack(char)
	for _,cn in ipairs(LocalToolConns) do pcall(function() cn:Disconnect() end) end
	table.clear(LocalToolConns)
	if not char then return end
	local hum=char:FindFirstChildOfClass("Humanoid")
	if hum then
		table.insert(LocalToolConns,hum.Jumping:Connect(function(active)
			if active then applyJumpVelocityBoost(char) end
		end))
	end
	local function hookTool(t)
		if t:IsA("Tool") then
			if State.NoRecoil then patchRecoilContainer(t) end
			table.insert(LocalToolConns,t.Activated:Connect(function()
				lastWeaponFireClock=tick()
				evaluateHitChance(true)
			end))
		end
	end
	for _,ch in ipairs(char:GetChildren()) do hookTool(ch) end
	table.insert(LocalToolConns,char.ChildAdded:Connect(hookTool))
	if State.NoFreeze then task.defer(applyNoFreeze,char) end
	if State.FlyEnabled then task.defer(applyFlyState,true) end
	if State.ThirdPerson then task.defer(applyThirdPerson,true) end
	if State.SelfChams then task.defer(updateSelfChams) end
	if State.ChinaHat then task.defer(updateChinaHat) end
	if State.TrailEnabled then task.defer(updatePlayerTrail) end
	task.defer(applyWalkAndJumpStats,char)
end
if LocalPlayer.Character then bindLocalToolAttack(LocalPlayer.Character) end
trackConn(LocalPlayer.CharacterAdded:Connect(bindLocalToolAttack))

local ViewmodelConns={}
local function bindViewmodelShoot(cam)
	for _,cn in ipairs(ViewmodelConns) do pcall(function() cn:Disconnect() end) end
	table.clear(ViewmodelConns)
	if not cam then return end
	local function hookModel(m)
		if not m then return end
		table.insert(ViewmodelConns,m.DescendantAdded:Connect(function(d)
			if Unloaded then return end
			if d:IsA("ParticleEmitter") or d:IsA("PointLight") then
				lastWeaponFireClock=tick()
			elseif d:IsA("Sound") then
				local sn=d.Name:lower()
				if sn:find("fire") or sn:find("shoot") or sn:find("shot") or sn:find("gun") or sn:find("slash") or sn:find("stab") then
					lastWeaponFireClock=tick()
				end
			end
		end))
		for _,d in ipairs(m:GetDescendants()) do
			if d:IsA("Sound") then
				local sn=d.Name:lower()
				if sn:find("fire") or sn:find("shoot") or sn:find("shot") or sn:find("gun") or sn:find("slash") or sn:find("stab") then
					table.insert(ViewmodelConns,d.Played:Connect(function() lastWeaponFireClock=tick() end))
				end
			elseif d:IsA("ParticleEmitter") or d:IsA("PointLight") then
				table.insert(ViewmodelConns,d:GetPropertyChangedSignal("Enabled"):Connect(function()
					if d.Enabled then lastWeaponFireClock=tick() end
				end))
			end
		end
	end
	for _,c in ipairs(cam:GetChildren()) do hookModel(c) end
	table.insert(ViewmodelConns,cam.ChildAdded:Connect(hookModel))
end
if workspace.CurrentCamera then bindViewmodelShoot(workspace.CurrentCamera) end
trackConn(workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(function()
	if workspace.CurrentCamera then bindViewmodelShoot(workspace.CurrentCamera) end
end))

local function playRealHitsound()
	if not State.Hitsounds or Unloaded then return end
	local now=tick()
	if (now-lastHitsoundClock)<0.055 then return end
	lastHitsoundClock=now
	local id=HitsoundIds[State.HitsoundType] or HitsoundIds.Neverlose
	pcall(function()
		local snd=Instance.new("Sound")
		snd.SoundId=id
		snd.Volume=math.clamp(tonumber(State.SoundVolume) or 3,1,10)
		snd.Parent=workspace.CurrentCamera or SoundService
		snd:Play()
		pcall(function() SoundService:PlayLocalSound(snd) end)
		task.delay(2.5,function() if snd and snd.Parent then pcall(snd.Destroy,snd) end end)
	end)
end

local LastLocalKills,LastLocalDamage=0,0
local function bindLocalStatsMonitor()
	local function hookStatObj(obj)
		if not obj or not (obj:IsA("IntValue") or obj:IsA("NumberValue")) then return end
		local nl=obj.Name:lower()
		if nl:find("kill") or nl=="ko" or nl=="eliminations" or nl=="elims" then
			LastLocalKills=obj.Value
			trackConn(obj.Changed:Connect(function(newVal)
				if Unloaded then return end
				if newVal>LastLocalKills and State.Hitsounds and State.SoundsType=="Deadsound" then
					playRealHitsound()
				end
				LastLocalKills=newVal
			end))
		elseif nl:find("damage") or nl=="dmg" or nl=="adr" or nl:find("hit") then
			LastLocalDamage=obj.Value
			trackConn(obj.Changed:Connect(function(newVal)
				if Unloaded then return end
				if newVal>LastLocalDamage and State.Hitsounds and State.SoundsType=="Hitsound" then
					playRealHitsound()
				end
				LastLocalDamage=newVal
			end))
		end
	end
	for _,folderName in ipairs({"leaderstats","Status","Data"}) do
		local f=LocalPlayer:FindFirstChild(folderName)
		if f then
			for _,c in ipairs(f:GetChildren()) do hookStatObj(c) end
			trackConn(f.ChildAdded:Connect(hookStatObj))
		end
	end
	trackConn(LocalPlayer.ChildAdded:Connect(function(c)
		if c.Name=="leaderstats" or c.Name=="Status" or c.Name=="Data" then
			for _,sub in ipairs(c:GetChildren()) do hookStatObj(sub) end
			trackConn(c.ChildAdded:Connect(hookStatObj))
		end
	end))
end
bindLocalStatsMonitor()

local hookedHitRemotes=setmetatable({},{__mode="k"})
local function hookServerHitConfirmRemote(rem)
	if not rem or not rem:IsA("RemoteEvent") or hookedHitRemotes[rem] then return end
	local n=rem.Name:lower()
	if n:find("hitmarker") or n:find("hitconfirm") or n:find("damageindicator") or n:find("showdamage") or n=="hit" or n=="damaged" or n=="kill" then
		hookedHitRemotes[rem]=true
		trackConn(rem.OnClientEvent:Connect(function(...)
			if not State.Hitsounds or Unloaded then return end
			local isKillEvent=n:find("kill")~=nil
			local args={...}
			for i=1,#args do
				local a=args[i]
				if a==LocalPlayer or a==LocalPlayer.Name or a==LocalPlayer.UserId then
					if isKillEvent and State.SoundsType=="Deadsound" then
						playRealHitsound()
					elseif not isKillEvent and State.SoundsType=="Hitsound" then
						playRealHitsound()
					end
					return
				end
			end
		end))
	end
end

for _,obj in ipairs(ReplicatedStorage:GetDescendants()) do
	if obj:IsA("RemoteEvent") then hookServerHitConfirmRemote(obj) end
end
trackConn(ReplicatedStorage.DescendantAdded:Connect(function(obj)
	if obj:IsA("RemoteEvent") then hookServerHitConfirmRemote(obj) end
end))

local function didLocalPlayerDamageEnemy(plr,char,hum)
	if not plr or plr==LocalPlayer or not char or not hum then return false end
	if isSameTeam(plr,LocalPlayer) then return false end
	if char:FindFirstChildOfClass("ForceField") then return false end
	local myChar=LocalPlayer.Character
	local myHum=myChar and myChar:FindFirstChildOfClass("Humanoid")
	local myHp=getRealPlayerHealth(LocalPlayer,myChar,myHum)
	if not myHum or myHp<=0 then return false end

	local creator=hum:FindFirstChild("creator") or char:FindFirstChild("creator")
	if creator and creator:IsA("ObjectValue") then
		return creator.Value==LocalPlayer
	end
	local attr=hum:GetAttribute("LastDamager") or char:GetAttribute("LastDamager") or hum:GetAttribute("Attacker") or char:GetAttribute("Attacker")
	if attr~=nil then
		return (attr==LocalPlayer.Name or attr==LocalPlayer.UserId)
	end

	local now=tick()
	if (now-(lastDamagedByMe[plr] or 0))<=0.6 then return true end
	if isFiringInput or (now-lastWeaponFireClock)<=1.15 or (State.SilentAim and CurrentTarget==plr) then
		if CurrentTarget==plr then return true end
		local cam=workspace.CurrentCamera
		local targetHrp=char:FindFirstChild("HumanoidRootPart") or char:FindFirstChild("Head")
		if cam and targetHrp then
			local toEnemy=targetHrp.Position-cam.CFrame.Position
			if toEnemy.Magnitude>0.1 and toEnemy.Magnitude<600 and cam.CFrame.LookVector:Dot(toEnemy.Unit)>=0.85 then
				return true
			end
		end
	end
	return false
end

local PlayerConns={}
local function clearPlayerConns(plr)
	if PlayerConns[plr] then
		for _,cn in ipairs(PlayerConns[plr]) do pcall(function() cn:Disconnect() end) end
		PlayerConns[plr]=nil
	end
end

local function monitorEnemyHitsound(plr,char)
	if not plr or plr==LocalPlayer or not char or Unloaded then return end
	clearPlayerConns(plr)
	PlayerConns[plr]={}
	local hum=char:FindFirstChildOfClass("Humanoid") or char:WaitForChild("Humanoid",5)
	if not hum or Unloaded then return end
	local lastHp=getRealPlayerHealth(plr,char,hum)
	local deathSoundPlayed=false

	local function onHealthUpdate(newHp)
		if Unloaded then return end
		if newHp<lastHp and lastHp>0 then
			local dmgUs=didLocalPlayerDamageEnemy(plr,char,hum)
			if dmgUs then lastDamagedByMe[plr]=tick() end
			if State.Hitsounds then
				if State.SoundsType=="Hitsound" and dmgUs then
					playRealHitsound()
				elseif State.SoundsType=="Deadsound" and newHp<=0 and not deathSoundPlayed then
					if dmgUs or ((tick()-(lastDamagedByMe[plr] or 0))<=1.5) then
						deathSoundPlayed=true
						playRealHitsound()
					end
				end
			end
		end
		if newHp>0 then deathSoundPlayed=false end
		lastHp=newHp
	end

	local c1=hum.HealthChanged:Connect(function()
		onHealthUpdate(getRealPlayerHealth(plr,char,hum))
	end)
	local c2=hum.Died:Connect(function()
		if not Unloaded and not deathSoundPlayed and State.Hitsounds and State.SoundsType=="Deadsound" then
			if didLocalPlayerDamageEnemy(plr,char,hum) or ((tick()-(lastDamagedByMe[plr] or 0))<=1.5) then
				deathSoundPlayed=true
				playRealHitsound()
			end
		end
	end)
	table.insert(PlayerConns[plr],c1)
	table.insert(PlayerConns[plr],c2)

	for _,attrName in ipairs({"Health","HP","CurrentHealth","CurrentHP"}) do
		table.insert(PlayerConns[plr],char:GetAttributeChangedSignal(attrName):Connect(function()
			onHealthUpdate(getRealPlayerHealth(plr,char,hum))
		end))
		table.insert(PlayerConns[plr],plr:GetAttributeChangedSignal(attrName):Connect(function()
			onHealthUpdate(getRealPlayerHealth(plr,char,hum))
		end))
	end
	for _,container in ipairs({char,plr,plr:FindFirstChild("Status"),plr:FindFirstChild("Data")}) do
		if container then
			for _,vn in ipairs({"Health","HP","CurrentHealth","CurrentHP"}) do
				local o=container:FindFirstChild(vn)
				if o and (o:IsA("NumberValue") or o:IsA("IntValue")) then
					table.insert(PlayerConns[plr],o.Changed:Connect(function()
						onHealthUpdate(getRealPlayerHealth(plr,char,hum))
					end))
				end
			end
		end
	end
end

local function setupPlayerMonitor(plr)
	if plr==LocalPlayer then return end
	if plr.Character then task.spawn(monitorEnemyHitsound,plr,plr.Character) end
	trackConn(plr.CharacterAdded:Connect(function(c) monitorEnemyHitsound(plr,c) end))
end

for _,plr in ipairs(Players:GetPlayers()) do setupPlayerMonitor(plr) end
trackConn(Players.PlayerAdded:Connect(setupPlayerMonitor))

local function aimbotLoop()
	while State.SilentAim and not Unloaded do
		local plr,tp,tpart,dist=getClosestPlayer(false,false)
		CurrentTarget,CurrentTargetPart,CurrentTargetDist=plr,tpart,dist or 0
		if plr then
			if plr~=lastRolledTarget then lastRolledTarget=plr evaluateHitChance(true) end
			local cam=workspace.CurrentCamera
			if tp and cam and evaluateHitChance(false) then
				cam.CFrame=CFrame.new(cam.CFrame.Position,tp)
			end
		else
			lastRolledTarget=nil
		end
		task.wait(0.005)
	end
end

local function toggleAimbot(v)
	State.SilentAim=v
	if aimbotThread then pcall(task.cancel,aimbotThread) aimbotThread=nil end
	if v then
		evaluateHitChance(true)
		aimbotThread=trackThread(aimbotLoop)
	else
		CurrentTarget,CurrentTargetPart,CurrentTargetDist,lastRolledTarget=nil,nil,0,nil
	end
end

-- Auto Win
local function triggerBuiltInFire()
	lastWeaponFireClock=tick()
	isFiringInput=true
	local ch=LocalPlayer.Character
	local tl=ch and ch:FindFirstChildOfClass("Tool")
	if tl then
		pcall(function() tl:Activate() end)
	end
	pcall(function()
		if type(mouse1press)=="function" then
			mouse1press()
			task.delay(0.035,function() pcall(mouse1release) end)
		end
	end)
	for _,folderName in ipairs({"Remotes","Events","Network","WeaponRemotes"}) do
		local f=ReplicatedStorage:FindFirstChild(folderName)
		if f then
			for _,rem in ipairs(f:GetDescendants()) do
				if rem:IsA("RemoteEvent") then
					local rn=rem.Name:lower()
					if rn=="shoot" or rn=="fire" or rn=="fireweapon" or rn=="shootweapon" then
						pcall(function() rem:FireServer() end)
					end
				end
			end
		end
	end
end

local function getSafeEvasiveSkyPosition(targetPos)
	local sumPos=Vector3.zero
	local count=0
	for _,plr in ipairs(Players:GetPlayers()) do
		if plr~=LocalPlayer and not isSameTeam(plr,LocalPlayer) and not isInLobbyOrSpec(plr) then
			local ch=plr.Character
			local hrp=ch and ch:FindFirstChild("HumanoidRootPart")
			local hum=ch and ch:FindFirstChildOfClass("Humanoid")
			local hp=getRealPlayerHealth(plr,ch,hum)
			if hrp and hp>0 then
				sumPos=sumPos+hrp.Position
				count=count+1
			end
		end
	end
	local anchor=targetPos or ((count>0) and (sumPos/count) or nil)
	if anchor then
		local t=tick()*3.5
		local orbitOffset=Vector3.new(math.cos(t)*6.5,115,math.sin(t)*6.5)
		return anchor+orbitOffset
	end
	for _,obj in ipairs(workspace:GetDescendants()) do
		if obj:IsA("SpawnLocation") or obj.Name:lower():find("spawn") then
			if obj:IsA("BasePart") then
				return obj.Position+Vector3.new(0,115,0)
			end
		end
	end
	return nil
end

local function autoWinLoop()
	local lastShotTick=0
	while State.AutoWin and not Unloaded do
		local ch=LocalPlayer.Character
		local hrp=ch and ch:FindFirstChild("HumanoidRootPart")
		local hum=ch and ch:FindFirstChildOfClass("Humanoid")
		local myHp=getRealPlayerHealth(LocalPlayer,ch,hum)

		if hrp and hum and myHp>0 and not isInLobbyOrSpec(LocalPlayer) then
			local targetPlr,targetPos,targetPart,dist=getClosestPlayer(true,true)
			local skyPos=getSafeEvasiveSkyPosition(targetPos)

			pcall(function()
				hum.PlatformStand=true
				hrp.AssemblyLinearVelocity=Vector3.zero
				hrp.AssemblyAngularVelocity=Vector3.zero
				for _,part in ipairs(ch:GetChildren()) do
					if part:IsA("BasePart") then
						part.CanCollide=false
						part.CanTouch=false
					end
				end
			end)

			if skyPos then
				if targetPos then
					hrp.CFrame=CFrame.new(skyPos,targetPos)
				else
					hrp.CFrame=CFrame.new(skyPos)
				end
			end

			local cam=workspace.CurrentCamera
			if targetPlr and targetPos and cam then
				CurrentTarget=targetPlr
				CurrentTargetPart=targetPart
				CurrentTargetDist=dist or 0
				cam.CFrame=CFrame.new(cam.CFrame.Position,targetPos)
				lastDamagedByMe[targetPlr]=tick()
				if (tick()-lastShotTick)>=0.08 then
					lastShotTick=tick()
					triggerBuiltInFire()
				end
			else
				isFiringInput=false
			end
		else
			isFiringInput=false
		end
		task.wait(0.012)
	end
	isFiringInput=false
	local ch=LocalPlayer.Character
	local hum=ch and ch:FindFirstChildOfClass("Humanoid")
	if hum and not State.FlyEnabled then
		pcall(function()
			hum.PlatformStand=false
			hum:ChangeState(Enum.HumanoidStateType.GettingUp)
		end)
	end
end

local function toggleAutoWin(v)
	State.AutoWin=v
	if autoWinThread then pcall(task.cancel,autoWinThread) autoWinThread=nil end
	if v then
		autoWinThread=trackThread(autoWinLoop)
	else
		isFiringInput=false
		local ch=LocalPlayer.Character
		local hum=ch and ch:FindFirstChildOfClass("Humanoid")
		if hum and not State.FlyEnabled then
			pcall(function()
				hum.PlatformStand=false
				hum:ChangeState(Enum.HumanoidStateType.GettingUp)
			end)
		end
	end
end

UI.ToggleSilentAim=UI.TabCombat:Toggle({Title=L("SilentAim"),Value=false,Callback=function(v)
	if isLoadingConfig then return end
	toggleAimbot(v)
	updateArrayListHud()
end})
UI.ToggleSilentTeamCheck=UI.TabCombat:Toggle({Title=L("SilentTeamCheck"),Value=true,Callback=function(v)
	if isLoadingConfig then return end
	State.SilentTeamCheck=v
end})
UI.DropSilentMode=UI.TabCombat:Dropdown({Title=L("SilentMode"),Values={"Head","Torso"},Value="Head",Callback=function(v)
	if isLoadingConfig then return end
	State.SilentMode=v
end})
UI.SliderHitChance=UI.TabCombat:Slider({Title=L("HitChance"),Step=1,Value={Min=1,Max=100,Default=100},Callback=function(v)
	if isLoadingConfig then return end
	State.HitChance=math.clamp(tonumber(v) or 100,1,100)
	evaluateHitChance(true)
end})
UI.ToggleShowCircle=UI.TabCombat:Toggle({Title=L("ShowCircle"),Value=false,Callback=function(v)
	if isLoadingConfig then return end
	State.ShowCircle=v
	CircleGui.Enabled=v
end})
UI.PickerCircleColor=UI.TabCombat:Colorpicker({Title=L("CircleColor"),Default=DEFAULT_WHITE,Callback=function(c)
	if isLoadingConfig then return end
	State.CircleColor=c
	updateCircleVisual()
end})
UI.SliderCircleFill=UI.TabCombat:Slider({Title=L("CircleFill"),Step=1,Value={Min=0,Max=100,Default=14},Callback=function(v)
	if isLoadingConfig then return end
	State.CircleFill=math.clamp(tonumber(v) or 14,0,100)
	updateCircleVisual()
end})
UI.SliderCircleSize=UI.TabCombat:Slider({Title=L("CircleSize"),Step=1,Value={Min=20,Max=400,Default=100},Callback=function(v)
	if isLoadingConfig then return end
	State.CircleRadius=math.clamp(tonumber(v) or 100,20,400)
	updateCircleVisual()
end})
UI.ToggleNoRecoil=UI.TabCombat:Toggle({Title=L("NoRecoil"),Value=false,Callback=function(v)
	if isLoadingConfig then return end
	applyDefusalNoRecoil(v)
	updateArrayListHud()
end})

-- Optimization & Visual Controls
local OrigLighting={GlobalShadows=Lighting.GlobalShadows,FogEnd=Lighting.FogEnd,EnvironmentDiffuseScale=Lighting.EnvironmentDiffuseScale,EnvironmentSpecularScale=Lighting.EnvironmentSpecularScale,Technology=Lighting.Technology}
local DisabledPostEffects,FpsDescConn={},nil

local function optimizePart(obj)
	if obj:IsA("BasePart") then obj.CastShadow=false
	elseif obj:IsA("ParticleEmitter") or obj:IsA("Trail") or obj:IsA("Beam") or obj:IsA("Fire") or obj:IsA("Smoke") or obj:IsA("Sparkles") then obj.Enabled=false end
end

local function applyFpsBoost(enabled)
	State.FpsBoost=enabled
	task.spawn(function()
		pcall(function()
			if enabled then
				OrigLighting.GlobalShadows,OrigLighting.FogEnd,OrigLighting.EnvironmentDiffuseScale,OrigLighting.EnvironmentSpecularScale,OrigLighting.Technology=Lighting.GlobalShadows,Lighting.FogEnd,Lighting.EnvironmentDiffuseScale,Lighting.EnvironmentSpecularScale,Lighting.Technology
				Lighting.GlobalShadows,Lighting.FogEnd,Lighting.EnvironmentDiffuseScale,Lighting.EnvironmentSpecularScale,Lighting.Technology=false,9e9,0,0,Enum.Technology.Compatibility
				for _,v in ipairs(Lighting:GetChildren()) do
					if v:IsA("PostEffect") and v.Enabled then DisabledPostEffects[v]=true v.Enabled=false end
				end
				local terrain=workspace:FindFirstChildOfClass("Terrain")
				if terrain then terrain.WaterWaveSize,terrain.WaterWaveSpeed,terrain.WaterReflectance,terrain.WaterTransparency=0,0,0,0 end
				if not FpsDescConn then
					FpsDescConn=trackConn(workspace.DescendantAdded:Connect(function(d) if State.FpsBoost then optimizePart(d) end end))
				end
				settings().Rendering.QualityLevel=1
				local desc=workspace:GetDescendants()
				for i=1,#desc do
					if not State.FpsBoost or Unloaded then break end
					optimizePart(desc[i])
					if i%250==0 then task.wait() end
				end
			else
				Lighting.GlobalShadows,Lighting.FogEnd,Lighting.EnvironmentDiffuseScale,Lighting.EnvironmentSpecularScale,Lighting.Technology=OrigLighting.GlobalShadows,OrigLighting.FogEnd,OrigLighting.EnvironmentDiffuseScale,OrigLighting.EnvironmentSpecularScale,OrigLighting.Technology
				for v in pairs(DisabledPostEffects) do if v and v.Parent then v.Enabled=true end end
				table.clear(DisabledPostEffects)
			end
		end)
	end)
end

local PingLoopThread=nil
local function applyPingOptimization(enabled)
	State.PingOpt=enabled
	if PingLoopThread then pcall(task.cancel,PingLoopThread) PingLoopThread=nil end
	pcall(function() local s=settings() if s and s:FindFirstChild("Network") then s.Network.IncomingReplicationLag=0 end end)
	if enabled then
		PingLoopThread=trackThread(function()
			while State.PingOpt and not Unloaded do
				pcall(function()
					local ch=LocalPlayer.Character
					local hrp=ch and ch:FindFirstChild("HumanoidRootPart")
					if hrp then LocalPlayer.ReplicationFocus=hrp end
					local s=settings()
					if s and s:FindFirstChild("Network") then s.Network.IncomingReplicationLag=0 end
				end)
				task.wait(1.5)
			end
		end)
	else
		pcall(function() LocalPlayer.ReplicationFocus=nil end)
	end
end

UI.ToggleEspBox=UI.TabVisuals:Toggle({Title=L("EspBox"),Value=false,Callback=function(v)
	if isLoadingConfig then return end
	State.EspBox=v
	updateEspBoxes()
	updateArrayListHud()
end})
UI.ToggleEspTeamCheck=UI.TabVisuals:Toggle({Title=L("EspTeamCheck"),Value=true,Callback=function(v)
	if isLoadingConfig then return end
	State.EspTeamCheck=v
	updateEspBoxes()
	updatePlayerLines()
end})
UI.PickerEspBoxColor=UI.TabVisuals:Colorpicker({Title=L("EspBoxColor"),Default=DEFAULT_WHITE,Callback=function(c)
	if isLoadingConfig then return end
	State.EspBoxColor=c
	updateEspBoxes()
end})
UI.ToggleShowNicknameEsp=UI.TabVisuals:Toggle({Title=L("ShowNicknameEsp"),Value=true,Callback=function(v)
	if isLoadingConfig then return end
	State.ShowNicknameEsp=v
	updateEspBoxes()
end})
UI.ToggleShowHpEsp=UI.TabVisuals:Toggle({Title=L("ShowHpEsp"),Value=true,Callback=function(v)
	if isLoadingConfig then return end
	State.ShowHpEsp=v
	updateEspBoxes()
end})
UI.ToggleShowGunEsp=UI.TabVisuals:Toggle({Title=L("ShowGunEsp"),Value=true,Callback=function(v)
	if isLoadingConfig then return end
	State.ShowGunEsp=v
	updateEspBoxes()
end})
UI.ToggleShowDistanceEsp=UI.TabVisuals:Toggle({Title=L("ShowDistanceEsp"),Value=true,Callback=function(v)
	if isLoadingConfig then return end
	State.ShowDistanceEsp=v
	updateEspBoxes()
end})
UI.PickerTextEspColor=UI.TabVisuals:Colorpicker({Title=L("TextEspColor"),Default=DEFAULT_WHITE,Callback=function(c)
	if isLoadingConfig then return end
	State.TextEspColor=c
	updateEspBoxes()
end})
UI.ToggleSelfChams=UI.TabVisuals:Toggle({Title=L("SelfChams"),Value=false,Callback=function(v)
	if isLoadingConfig then return end
	State.SelfChams=v
	updateSelfChams()
	updateArrayListHud()
end})
UI.DropSelfChamsStyle=UI.TabVisuals:Dropdown({Title=L("SelfChamsStyle"),Values={"ForceField","Neon","Glass"},Value="ForceField",Callback=function(v)
	if isLoadingConfig then return end
	State.SelfChamsStyle=v
	updateSelfChams()
end})
UI.PickerSelfChamsColor=UI.TabVisuals:Colorpicker({Title=L("SelfChamsColor"),Default=DEFAULT_WHITE,Callback=function(c)
	if isLoadingConfig then return end
	State.SelfChamsColor=c
	updateSelfChams()
end})
UI.ToggleChinaHat=UI.TabVisuals:Toggle({Title=L("ChinaHat"),Value=false,Callback=function(v)
	if isLoadingConfig then return end
	State.ChinaHat=v
	updateChinaHat()
	updateArrayListHud()
end})
UI.PickerChinaHatColor=UI.TabVisuals:Colorpicker({Title=L("ChinaHatColor"),Default=DEFAULT_WHITE,Callback=function(c)
	if isLoadingConfig then return end
	State.ChinaHatColor=c
	updateChinaHat()
end})
UI.SliderChinaHatTransparency=UI.TabVisuals:Slider({Title=L("ChinaHatTransparency"),Step=1,Value={Min=0,Max=90,Default=35},Callback=function(v)
	if isLoadingConfig then return end
	State.ChinaHatTransparency=math.clamp(tonumber(v) or 35,0,90)
	updateChinaHat()
end})
UI.ToggleLandingCircle=UI.TabVisuals:Toggle({Title=L("LandingCircle"),Value=false,Callback=function(v)
	if isLoadingConfig then return end
	State.LandingCircle=v
	updateArrayListHud()
end})
UI.PickerLandingCircleColor=UI.TabVisuals:Colorpicker({Title=L("LandingCircleColor"),Default=DEFAULT_WHITE,Callback=function(c)
	if isLoadingConfig then return end
	State.LandingCircleColor=c
end})
UI.ToggleTrail=UI.TabVisuals:Toggle({Title=L("Trail"),Value=false,Callback=function(v)
	if isLoadingConfig then return end
	State.TrailEnabled=v
	updatePlayerTrail()
	updateArrayListHud()
end})
UI.PickerTrailColor=UI.TabVisuals:Colorpicker({Title=L("TrailColor"),Default=DEFAULT_WHITE,Callback=function(c)
	if isLoadingConfig then return end
	State.TrailColor=c
	updatePlayerTrail()
end})
UI.ToggleLines=UI.TabVisuals:Toggle({Title=L("Lines"),Value=false,Callback=function(v)
	if isLoadingConfig then return end
	State.Lines=v
	updatePlayerLines()
	updateArrayListHud()
end})
UI.PickerLinesColor=UI.TabVisuals:Colorpicker({Title=L("LinesColor"),Default=DEFAULT_WHITE,Callback=function(c)
	if isLoadingConfig then return end
	State.LinesColor=c
	updatePlayerLines()
end})
UI.SliderLinesDistance=UI.TabVisuals:Slider({Title=L("LinesDistance"),Step=1,Value={Min=50,Max=200,Default=100},Callback=function(v)
	if isLoadingConfig then return end
	State.LinesDistance=math.clamp(math.floor((tonumber(v) or 100)+0.5),50,200)
	updatePlayerLines()
end})
UI.ToggleInvisSmoke=UI.TabVisuals:Toggle({Title=L("InvisSmoke"),Value=false,Callback=function(v)
	if isLoadingConfig then return end
	updateInvisSmoke(v)
	updateArrayListHud()
end})
UI.ToggleNoFlash=UI.TabVisuals:Toggle({Title=L("NoFlash"),Value=false,Callback=function(v)
	if isLoadingConfig then return end
	updateNoFlash(v)
	updateArrayListHud()
end})
UI.ToggleArrayList=UI.TabVisuals:Toggle({Title=L("ArrayList"),Value=false,Callback=function(v)
	if isLoadingConfig then return end
	State.ArrayList=v
	updateArrayListHud()
end})
UI.SliderTimeOfDay=UI.TabVisuals:Slider({Title=L("TimeOfDay"),Step=1,Value={Min=0,Max=24,Default=State.TimeOfDay},Callback=function(v)
	if isLoadingConfig then return end
	local val=math.clamp(math.floor((tonumber(v) or 14)+0.5),0,24)
	State.TimeOfDay=val
	timeChangedByUser=true
	Lighting.ClockTime=val
end})
UI.ToggleFpsBoost=UI.TabVisuals:Toggle({Title=L("FpsBoost"),Value=false,Callback=function(v)
	if isLoadingConfig then return end
	applyFpsBoost(v)
	updateArrayListHud()
end})
UI.TogglePingOpt=UI.TabVisuals:Toggle({Title=L("PingOpt"),Value=false,Callback=function(v)
	if isLoadingConfig then return end
	applyPingOptimization(v)
	updateArrayListHud()
end})

-- Misc Tab
UI.ToggleSpinbot=UI.TabMisc:Toggle({Title=L("Spinbot"),Value=false,Callback=function(v)
	if isLoadingConfig then return end
	State.Spinbot=v
	updateArrayListHud()
end})
UI.SliderSpinSpeed=UI.TabMisc:Slider({Title=L("SpinSpeed"),Step=1,Value={Min=1,Max=200,Default=50},Callback=function(v)
	if isLoadingConfig then return end
	State.SpinSpeed=tonumber(v) or 50
end})
UI.ToggleThirdPerson=UI.TabMisc:Toggle({Title=L("ThirdPerson"),Value=false,Callback=function(v)
	if isLoadingConfig then return end
	applyThirdPerson(v)
	updateArrayListHud()
end})
UI.ToggleNoFreeze=UI.TabMisc:Toggle({Title=L("NoFreeze"),Value=false,Callback=function(v)
	if isLoadingConfig then return end
	State.NoFreeze=v
	if v then applyNoFreeze() end
	updateArrayListHud()
end})
UI.ToggleAntiSpectate=UI.TabMisc:Toggle({Title=L("AntiSpectate"),Value=false,Callback=function(v)
	if isLoadingConfig then return end
	applyAntiSpectate(v)
	updateArrayListHud()
end})
UI.ToggleAutoWin=UI.TabMisc:Toggle({Title=L("AutoWin"),Value=false,Callback=function(v)
	if isLoadingConfig then return end
	toggleAutoWin(v)
	updateArrayListHud()
end})
UI.ToggleAspectRatio=UI.TabMisc:Toggle({Title=L("AspectRatio"),Value=false,Callback=function(v)
	if isLoadingConfig then return end
	State.AspectRatio=v
	updateArrayListHud()
end})
UI.SliderAspectRatioValue=UI.TabMisc:Slider({Title=L("AspectRatioValue"),Step=1,Value={Min=40,Max=150,Default=100},Callback=function(v)
	if isLoadingConfig then return end
	State.AspectRatioValue=math.clamp(math.floor((tonumber(v) or 100)+0.5),40,150)
	updateArrayListHud()
end})
UI.ToggleCustomFov=UI.TabMisc:Toggle({Title=L("CustomFov"),Value=false,Callback=function(v)
	if isLoadingConfig then return end
	State.CustomFov=v
	if not v and workspace.CurrentCamera then
		workspace.CurrentCamera.FieldOfView=InitialCameraFov
	end
	updateArrayListHud()
end})
UI.SliderCustomFovValue=UI.TabMisc:Slider({Title=L("CustomFovValue"),Step=1,Value={Min=30,Max=120,Default=70},Callback=function(v)
	if isLoadingConfig then return end
	State.CustomFovValue=math.clamp(math.floor((tonumber(v) or 70)+0.5),30,120)
	updateArrayListHud()
end})
UI.BtnInfiniteYield=UI.TabMisc:Button({
	Title=L("InfiniteYield"),
	Callback=function()
		if infiniteYieldInjected then
			pcall(function()
				WindUI:Notify({Title="Litvin",Content=L("IYOnce"),Duration=2.5})
			end)
			return
		end
		infiniteYieldInjected=true
		pcall(function()
			WindUI:Notify({Title="Litvin",Content=L("IYDone"),Duration=2.5})
		end)
		task.spawn(function()
			local src=safeHttpGet("https://raw.githubusercontent.com/EdgeIY/infiniteyield/master/source",4)
			if src then
				pcall(function() loadstring(src)() end)
			end
		end)
	end
})

UI.ToggleCustomCrosshair=UI.TabMisc:Toggle({Title=L("CustomCrosshair"),Value=false,Callback=function(v)
	if isLoadingConfig then return end
	applyCustomCrosshair(v)
	updateArrayListHud()
end})
UI.ToggleSpinCustomCh=UI.TabMisc:Toggle({Title=L("SpinCustomCrosshair"),Value=false,Callback=function(v)
	if isLoadingConfig then return end
	State.SpinCustomCrosshair=v
	if not v then CustomChHolder.Rotation=0 end
end})
UI.PickerCustomChColor=UI.TabMisc:Colorpicker({Title=L("CustomChColor"),Default=DEFAULT_WHITE,Callback=function(c)
	if isLoadingConfig then return end
	State.CustomChColor=c
	updateCustomCrosshairStyle()
end})
UI.SliderCustomChSize=UI.TabMisc:Slider({Title=L("CustomChSize"),Step=1,Value={Min=4,Max=40,Default=13},Callback=function(v)
	if isLoadingConfig then return end
	State.CustomChSize=math.clamp(tonumber(v) or 13,4,40)
	updateCustomCrosshairStyle()
end})
UI.SliderCustomChSpeed=UI.TabMisc:Slider({Title=L("CustomChSpeed"),Step=1,Value={Min=0,Max=30,Default=8},Callback=function(v)
	if isLoadingConfig then return end
	State.CustomChSpeed=math.clamp(tonumber(v) or 8,0,30)
end})
UI.SliderCustomChThick=UI.TabMisc:Slider({Title=L("CustomChThick"),Step=1,Value={Min=1,Max=10,Default=3},Callback=function(v)
	if isLoadingConfig then return end
	State.CustomChThick=math.clamp(tonumber(v) or 3,1,10)
	updateCustomCrosshairStyle()
end})

UI.ToggleHitsounds=nil
UI.DropSoundsType=UI.TabMisc:Dropdown({Title=L("SoundsType"),Values={"Hitsound","Deadsound"},Value="Hitsound",Callback=function(v)
	if isLoadingConfig then return end
	State.SoundsType=v
	if UI.ToggleHitsounds then pcall(function() UI.ToggleHitsounds:SetTitle(v=="Deadsound" and "Deadsounds" or "Hitsounds") end) end
	updateArrayListHud()
end})
UI.ToggleHitsounds=UI.TabMisc:Toggle({Title="Hitsounds",Value=false,Callback=function(v)
	if isLoadingConfig then return end
	State.Hitsounds=v
	updateArrayListHud()
end})
UI.DropHitsoundType=UI.TabMisc:Dropdown({Title=L("HitsoundType"),Values={"Neverlose","Skeet","Rust"},Value="Neverlose",Callback=function(v)
	if isLoadingConfig then return end
	State.HitsoundType=v
end})
UI.SliderSoundVolume=UI.TabMisc:Slider({Title=L("SoundVolume"),Step=1,Value={Min=1,Max=10,Default=3},Callback=function(v)
	if isLoadingConfig then return end
	State.SoundVolume=math.clamp(math.floor((tonumber(v) or 3)+0.5),1,10)
end})

-- Player Tab
UI.SliderWalkSpeed=UI.TabPlayer:Slider({Title=L("WalkSpeed"),Step=1,Value={Min=16,Max=120,Default=16},Callback=function(v)
	if isLoadingConfig then return end
	State.WalkSpeed=math.clamp(math.floor((tonumber(v) or 16)+0.5),16,120)
	applyWalkAndJumpStats()
	updateArrayListHud()
end})
UI.SliderJumpPower=UI.TabPlayer:Slider({Title=L("JumpPower"),Step=1,Value={Min=50,Max=200,Default=50},Callback=function(v)
	if isLoadingConfig then return end
	State.JumpPower=math.clamp(math.floor((tonumber(v) or 50)+0.5),50,200)
	applyWalkAndJumpStats()
	updateArrayListHud()
end})
UI.SliderFlySpeed=UI.TabPlayer:Slider({Title=L("FlySpeed"),Step=1,Value={Min=10,Max=150,Default=50},Callback=function(v)
	if isLoadingConfig then return end
	State.FlySpeed=math.clamp(math.floor((tonumber(v) or 50)+0.5),10,150)
end})
UI.ToggleFly=UI.TabPlayer:Toggle({Title=L("Fly"),Value=false,Callback=function(v)
	if isLoadingConfig then return end
	applyFlyState(v)
	updateArrayListHud()
end})
UI.ToggleInfiniteJump=UI.TabPlayer:Toggle({Title=L("InfiniteJump"),Value=false,Callback=function(v)
	if isLoadingConfig then return end
	State.InfiniteJump=v
	updateArrayListHud()
end})
UI.ToggleNoclip=UI.TabPlayer:Toggle({Title=L("Noclip"),Value=false,Callback=function(v)
	if isLoadingConfig then return end
	applyNoclipState(v)
	updateArrayListHud()
end})

-- Configs & Settings
local ConfigFolder,SelectedConfigName,InputConfigName,MemoryConfigs="Litvin_Configs","default","default",{}
local function ensureConfigFolder()
	pcall(function()
		if type(isfolder)=="function" and type(makefolder)=="function" and not isfolder(ConfigFolder) then
			makefolder(ConfigFolder)
		end
	end)
end

local function serializeColor(c) return {math.floor(c.R*255+0.5),math.floor(c.G*255+0.5),math.floor(c.B*255+0.5)} end
local function deserializeColor(t,fb)
	if type(t)=="table" and #t>=3 then
		local r=tonumber(t[1]) or 255
		local g=tonumber(t[2]) or 255
		local b=tonumber(t[3]) or 255
		if r<=1 and g<=1 and b<=1 and (r>0 or g>0 or b>0) then
			return Color3.new(math.clamp(r,0,1),math.clamp(g,0,1),math.clamp(b,0,1))
		end
		return Color3.fromRGB(math.clamp(math.floor(r+0.5),0,255),math.clamp(math.floor(g+0.5),0,255),math.clamp(math.floor(b+0.5),0,255))
	end
	return fb
end

local function getSavedConfigList()
	local names,seen={},{}
	pcall(function()
		if type(listfiles)=="function" and type(isfolder)=="function" and isfolder(ConfigFolder) then
			local files=listfiles(ConfigFolder)
			if type(files)=="table" then
				for _,f in ipairs(files) do
					local b=tostring(f):match("([^/\\]+)%.json$")
					if b and not seen[b] then seen[b]=true table.insert(names,b) end
				end
			end
		end
	end)
	for k in pairs(MemoryConfigs) do if not seen[k] then seen[k]=true table.insert(names,k) end end
	if #names==0 then table.insert(names,"default") end
	return names
end

local function setUiElementValue(elem,val)
	if not elem then return end
	pcall(function()
		if typeof(val)=="Color3" then
			if type(elem.SetColor)=="function" then
				elem:SetColor(val)
			elseif type(elem.SetValue)=="function" then
				elem:SetValue(val)
			elseif type(elem.Set)=="function" then
				elem:Set(val)
			elseif type(elem.Update)=="function" then
				elem:Update(val)
			end
		else
			if type(elem.Set)=="function" then
				elem:Set(val)
			elseif type(elem.SetValue)=="function" then
				elem:SetValue(val)
			elseif type(elem.Select)=="function" then
				elem:Select(val)
			elseif type(elem.Update)=="function" then
				elem:Update(val)
			end
		end
	end)
end

local function refreshConfigDropdown()
	if UI.DropConfigs and type(UI.DropConfigs.Refresh)=="function" then
		local prevLoading=isLoadingConfig
		isLoadingConfig=true
		pcall(function()
			local list=getSavedConfigList()
			UI.DropConfigs:Refresh(list)
			local found=false
			for _,n in ipairs(list) do if n==SelectedConfigName then found=true break end end
			if not found and list[1] then SelectedConfigName=list[1] end
		end)
		isLoadingConfig=prevLoading
	end
end

local function saveConfigByName(name)
	if not name or name=="" then name="default" end
	local payload={}
	for k,v in pairs(State) do payload[k]=(typeof(v)=="Color3") and serializeColor(v) or v end
	local okEnc,encoded=pcall(function() return HttpService:JSONEncode(payload) end)
	if not okEnc then return end
	MemoryConfigs[name]=encoded
	SelectedConfigName=name
	task.spawn(function()
		ensureConfigFolder()
		pcall(function()
			if type(writefile)=="function" then writefile(ConfigFolder.."/"..name..".json",encoded) end
		end)
		refreshConfigDropdown()
	end)
end

local applyLanguageToUi

local function loadConfigByName(name)
	if isLoadingConfig or Unloaded then return end
	name=(name and name~="") and name or SelectedConfigName
	if not name or name=="" then return end
	SelectedConfigName=name
	isLoadingConfig=true
	task.spawn(function()
		if (tick()-ScriptStartTick)<0.2 then
			task.wait(0.2)
		end
		local okAll,errAll=pcall(function()
			local raw=MemoryConfigs[name]
			if not raw then
				pcall(function()
					if type(readfile)=="function" and type(isfile)=="function" then
						local p=ConfigFolder.."/"..name..".json"
						if isfile(p) then raw=readfile(p) end
					end
				end)
			end
			if type(raw)~="string" or raw=="" then return end
			local ok,data=pcall(function() return HttpService:JSONDecode(raw) end)
			if not ok or type(data)~="table" then return end

			local circCol=deserializeColor(data.CircleColor,DEFAULT_WHITE)
			local espCol=deserializeColor(data.EspBoxColor,DEFAULT_WHITE)
			local txtEspCol=deserializeColor(data.TextEspColor,DEFAULT_WHITE)
			local scCol=deserializeColor(data.SelfChamsColor,DEFAULT_WHITE)
			local chCol=deserializeColor(data.ChinaHatColor,DEFAULT_WHITE)
			local lcCol=deserializeColor(data.LandingCircleColor,DEFAULT_WHITE)
			local trCol=deserializeColor(data.TrailColor,DEFAULT_WHITE)
			local lnCol=deserializeColor(data.LinesColor,DEFAULT_WHITE)
			local custChCol=deserializeColor(data.CustomChColor,DEFAULT_WHITE)
			local thmCol=deserializeColor(data.ThemeColor,DEFAULT_WHITE)

			State.SilentTeamCheck=(data.SilentTeamCheck==nil) and true or (data.SilentTeamCheck==true)
			State.SilentMode=(data.SilentMode=="Torso") and "Torso" or "Head"
			State.HitChance=math.clamp(tonumber(data.HitChance) or 100,1,100)
			State.ShowCircle=(data.ShowCircle==true)
			CircleGui.Enabled=State.ShowCircle
			State.CircleColor=circCol
			State.CircleFill=math.clamp(tonumber(data.CircleFill) or 14,0,100)
			State.CircleRadius=math.clamp(tonumber(data.CircleRadius) or 100,20,400)
			updateCircleVisual()
			applyDefusalNoRecoil(data.NoRecoil==true)

			State.EspBoxColor=espCol
			State.TextEspColor=txtEspCol
			State.EspTeamCheck=(data.EspTeamCheck==nil) and true or (data.EspTeamCheck==true)
			State.ShowNicknameEsp=(data.ShowNicknameEsp==nil) and true or (data.ShowNicknameEsp==true)
			State.ShowHpEsp=(data.ShowHpEsp==nil) and true or (data.ShowHpEsp==true)
			State.ShowGunEsp=(data.ShowGunEsp==nil) and true or (data.ShowGunEsp==true)
			State.ShowDistanceEsp=(data.ShowDistanceEsp==nil) and true or (data.ShowDistanceEsp==true)
			State.EspBox=(data.EspBox==true)
			updateEspBoxes()

			State.SelfChamsColor=scCol
			State.SelfChamsStyle=({ForceField=true,Neon=true,Glass=true})[data.SelfChamsStyle] and data.SelfChamsStyle or "ForceField"
			State.SelfChams=(data.SelfChams==true)
			updateSelfChams()

			State.ChinaHatColor=chCol
			State.ChinaHatTransparency=math.clamp(tonumber(data.ChinaHatTransparency) or 35,0,90)
			State.ChinaHat=(data.ChinaHat==true)
			updateChinaHat()

			State.LandingCircleColor=lcCol
			State.LandingCircle=(data.LandingCircle==true)

			State.TrailColor=trCol
			State.TrailEnabled=(data.TrailEnabled==true)
			updatePlayerTrail()

			State.LinesColor=lnCol
			State.LinesDistance=math.clamp(math.floor((tonumber(data.LinesDistance) or 100)+0.5),50,200)
			State.Lines=(data.Lines==true)
			updatePlayerLines()
			updateInvisSmoke(data.InvisSmoke==true)
			updateNoFlash(data.NoFlash==true)
			State.ArrayList=(data.ArrayList==true)
			updateArrayListHud()

			if data.TimeOfDay~=nil then
				State.TimeOfDay=math.clamp(math.floor((tonumber(data.TimeOfDay) or State.TimeOfDay)+0.5),0,24)
				timeChangedByUser=true
				Lighting.ClockTime=State.TimeOfDay
			end

			State.SpinSpeed=math.clamp(tonumber(data.SpinSpeed) or 50,1,200)
			State.Spinbot=(data.Spinbot==true)
			applyThirdPerson(data.ThirdPerson==true)
			State.NoFreeze=(data.NoFreeze==true)
			if State.NoFreeze then applyNoFreeze() end
			applyAntiSpectate(data.AntiSpectate==true)
			local newAW=(data.AutoWin==true)
			if State.AutoWin~=newAW then toggleAutoWin(newAW) end

			State.AspectRatio=(data.AspectRatio==true)
			State.AspectRatioValue=math.clamp(math.floor((tonumber(data.AspectRatioValue) or 100)+0.5),40,150)
			State.CustomFov=(data.CustomFov==true)
			State.CustomFovValue=math.clamp(math.floor((tonumber(data.CustomFovValue) or 70)+0.5),30,120)
			if not State.CustomFov and workspace.CurrentCamera then
				workspace.CurrentCamera.FieldOfView=InitialCameraFov
			end

			State.CustomChColor=custChCol
			State.CustomChSize=math.clamp(tonumber(data.CustomChSize) or 13,4,40)
			State.CustomChSpeed=math.clamp(tonumber(data.CustomChSpeed) or 8,0,30)
			State.CustomChThick=math.clamp(tonumber(data.CustomChThick) or 3,1,10)
			State.SpinCustomCrosshair=(data.SpinCustomCrosshair==true)
			updateCustomCrosshairStyle()
			applyCustomCrosshair(data.CustomCrosshair==true)

			State.WalkSpeed=math.clamp(math.floor((tonumber(data.WalkSpeed) or 16)+0.5),16,120)
			State.JumpPower=math.clamp(math.floor((tonumber(data.JumpPower) or 50)+0.5),50,200)
			applyWalkAndJumpStats()
			State.FlySpeed=math.clamp(math.floor((tonumber(data.FlySpeed) or 50)+0.5),10,150)
			State.InfiniteJump=(data.InfiniteJump==true)
			applyNoclipState(data.NoclipEnabled==true)
			applyFlyState(data.FlyEnabled==true)

			State.SoundsType=(data.SoundsType=="Deadsound") and "Deadsound" or "Hitsound"
			State.Hitsounds=(data.Hitsounds==true)
			State.HitsoundType=(HitsoundIds[data.HitsoundType] and data.HitsoundType) or "Neverlose"
			State.SoundVolume=math.clamp(math.floor((tonumber(data.SoundVolume) or 3)+0.5),1,10)

			local newSA=(data.SilentAim==true)
			if State.SilentAim~=newSA then toggleAimbot(newSA) end
			local newFB=(data.FpsBoost==true)
			if State.FpsBoost~=newFB then applyFpsBoost(newFB) end
			local newPO=(data.PingOpt==true)
			if State.PingOpt~=newPO then applyPingOptimization(newPO) end

			if type(data.Language)=="string" and Languages[data.Language] and State.Language~=data.Language then
				State.Language=data.Language
				if applyLanguageToUi then applyLanguageToUi() end
			end

			setUiElementValue(UI.ToggleSilentAim,State.SilentAim)
			setUiElementValue(UI.ToggleSilentTeamCheck,State.SilentTeamCheck)
			setUiElementValue(UI.DropSilentMode,State.SilentMode)
			setUiElementValue(UI.SliderHitChance,State.HitChance)
			setUiElementValue(UI.ToggleShowCircle,State.ShowCircle)
			setUiElementValue(UI.PickerCircleColor,State.CircleColor)
			setUiElementValue(UI.SliderCircleFill,State.CircleFill)
			setUiElementValue(UI.SliderCircleSize,State.CircleRadius)
			setUiElementValue(UI.ToggleNoRecoil,State.NoRecoil)
			task.wait()

			setUiElementValue(UI.ToggleEspBox,State.EspBox)
			setUiElementValue(UI.ToggleEspTeamCheck,State.EspTeamCheck)
			setUiElementValue(UI.PickerEspBoxColor,State.EspBoxColor)
			setUiElementValue(UI.ToggleShowNicknameEsp,State.ShowNicknameEsp)
			setUiElementValue(UI.ToggleShowHpEsp,State.ShowHpEsp)
			setUiElementValue(UI.ToggleShowGunEsp,State.ShowGunEsp)
			setUiElementValue(UI.ToggleShowDistanceEsp,State.ShowDistanceEsp)
			setUiElementValue(UI.PickerTextEspColor,State.TextEspColor)
			setUiElementValue(UI.ToggleSelfChams,State.SelfChams)
			setUiElementValue(UI.DropSelfChamsStyle,State.SelfChamsStyle)
			setUiElementValue(UI.PickerSelfChamsColor,State.SelfChamsColor)
			setUiElementValue(UI.ToggleChinaHat,State.ChinaHat)
			setUiElementValue(UI.PickerChinaHatColor,State.ChinaHatColor)
			setUiElementValue(UI.SliderChinaHatTransparency,State.ChinaHatTransparency)
			setUiElementValue(UI.ToggleLandingCircle,State.LandingCircle)
			setUiElementValue(UI.PickerLandingCircleColor,State.LandingCircleColor)
			setUiElementValue(UI.ToggleTrail,State.TrailEnabled)
			setUiElementValue(UI.PickerTrailColor,State.TrailColor)
			setUiElementValue(UI.ToggleLines,State.Lines)
			setUiElementValue(UI.PickerLinesColor,State.LinesColor)
			setUiElementValue(UI.SliderLinesDistance,State.LinesDistance)
			setUiElementValue(UI.ToggleInvisSmoke,State.InvisSmoke)
			setUiElementValue(UI.ToggleNoFlash,State.NoFlash)
			setUiElementValue(UI.ToggleArrayList,State.ArrayList)
			setUiElementValue(UI.SliderTimeOfDay,State.TimeOfDay)
			setUiElementValue(UI.ToggleFpsBoost,State.FpsBoost)
			setUiElementValue(UI.TogglePingOpt,State.PingOpt)
			task.wait()

			setUiElementValue(UI.SliderSpinSpeed,State.SpinSpeed)
			setUiElementValue(UI.ToggleSpinbot,State.Spinbot)
			setUiElementValue(UI.ToggleThirdPerson,State.ThirdPerson)
			setUiElementValue(UI.ToggleNoFreeze,State.NoFreeze)
			setUiElementValue(UI.ToggleAntiSpectate,State.AntiSpectate)
			setUiElementValue(UI.ToggleAutoWin,State.AutoWin)
			setUiElementValue(UI.ToggleAspectRatio,State.AspectRatio)
			setUiElementValue(UI.SliderAspectRatioValue,State.AspectRatioValue)
			setUiElementValue(UI.ToggleCustomFov,State.CustomFov)
			setUiElementValue(UI.SliderCustomFovValue,State.CustomFovValue)
			setUiElementValue(UI.ToggleCustomCrosshair,State.CustomCrosshair)
			setUiElementValue(UI.ToggleSpinCustomCh,State.SpinCustomCrosshair)
			setUiElementValue(UI.PickerCustomChColor,State.CustomChColor)
			setUiElementValue(UI.SliderCustomChSize,State.CustomChSize)
			setUiElementValue(UI.SliderCustomChSpeed,State.CustomChSpeed)
			setUiElementValue(UI.SliderCustomChThick,State.CustomChThick)
			setUiElementValue(UI.DropSoundsType,State.SoundsType)
			pcall(function() UI.ToggleHitsounds:SetTitle(State.SoundsType=="Deadsound" and "Deadsounds" or "Hitsounds") end)
			setUiElementValue(UI.DropHitsoundType,State.HitsoundType)
			setUiElementValue(UI.SliderSoundVolume,State.SoundVolume)
			setUiElementValue(UI.ToggleHitsounds,State.Hitsounds)
			task.wait()

			setUiElementValue(UI.SliderWalkSpeed,State.WalkSpeed)
			setUiElementValue(UI.SliderJumpPower,State.JumpPower)
			setUiElementValue(UI.SliderFlySpeed,State.FlySpeed)
			setUiElementValue(UI.ToggleFly,State.FlyEnabled)
			setUiElementValue(UI.ToggleInfiniteJump,State.InfiniteJump)
			setUiElementValue(UI.ToggleNoclip,State.NoclipEnabled)
			task.wait()

			if not colorsEqual(State.ThemeColor,thmCol) then
				applyWindTheme(thmCol)
			end
			setUiElementValue(UI.PickerThemeColor,thmCol)
			updateArrayListHud()
		end)
		isLoadingConfig=false
		if not okAll and errAll then
			warn("[Litvin] Config load error:",errAll)
		end
	end)
end

local function deleteConfigByName(name)
	if not name or name=="" then return end
	MemoryConfigs[name]=nil
	pcall(function()
		if type(delfile)=="function" and type(isfile)=="function" then
			local p=ConfigFolder.."/"..name..".json"
			if isfile(p) then delfile(p) end
		end
	end)
	refreshConfigDropdown()
end

UI.DropLanguage=UI.TabSettings:Dropdown({Title=L("LangTitle"),Values={"Русский","English","العربية","中文","한국어"},Value="Русский",Callback=function(v)
	if not isLoadingConfig and Languages[v] then State.Language=v if applyLanguageToUi then applyLanguageToUi() end end
end})
UI.PickerThemeColor=UI.TabSettings:Colorpicker({Title=L("ThemeColor"),Default=DEFAULT_WHITE,Callback=function(c) if not isLoadingConfig then applyWindTheme(c) updateArrayListHud() end end})
UI.InputCfg=UI.TabSettings:Input({Title=L("ConfigName"),Placeholder="default",Callback=function(txt) if txt and txt~="" then InputConfigName=txt end end})
UI.DropConfigs=UI.TabSettings:Dropdown({Title=L("SelectConfig"),Values=getSavedConfigList(),Value=getSavedConfigList()[1] or "default",Callback=function(v) SelectedConfigName=v end})
UI.BtnSaveCfg=UI.TabSettings:Button({Title=L("SaveCfg"),Callback=function() saveConfigByName(InputConfigName) end})
UI.BtnLoadCfg=UI.TabSettings:Button({Title=L("LoadCfg"),Callback=function() loadConfigByName(SelectedConfigName) end})
UI.BtnDeleteCfg=UI.TabSettings:Button({Title=L("DeleteCfg"),Callback=function() deleteConfigByName(SelectedConfigName) end})

local function unloadScript()
	if Unloaded then return end
	Unloaded=true
	State.SilentAim,State.ShowCircle,State.EspBox,State.SelfChams,State.ChinaHat,State.LandingCircle,State.TrailEnabled,State.Lines,State.InvisSmoke,State.NoFlash,State.ArrayList,State.Spinbot,State.ThirdPerson,State.NoFreeze,State.AntiSpectate,State.AutoWin,State.AspectRatio,State.CustomFov,State.NoRecoil,State.Hitsounds,State.CustomCrosshair,State.SpinCustomCrosshair,State.FlyEnabled,State.InfiniteJump,State.NoclipEnabled=false,false,false,false,false,false,false,false,false,false,false,false,false,false,false,false,false,false,false,false,false,false,false,false,false
	pcall(function() RunService:UnbindFromRenderStep("Litvin_CameraMods") end)
	if aimbotThread then pcall(task.cancel,aimbotThread) aimbotThread=nil end
	if autoWinThread then pcall(task.cancel,autoWinThread) autoWinThread=nil end
	for _,c in ipairs(Connections) do pcall(function() c:Disconnect() end) end
	table.clear(Connections)
	for _,cn in ipairs(LocalToolConns) do pcall(function() cn:Disconnect() end) end
	table.clear(LocalToolConns)
	for _,cn in ipairs(ViewmodelConns) do pcall(function() cn:Disconnect() end) end
	table.clear(ViewmodelConns)
	for plr in pairs(PlayerConns) do clearPlayerConns(plr) end
	for _,t in ipairs(Threads) do pcall(task.cancel,t) end
	table.clear(Threads)
	for _,plr in ipairs(Players:GetPlayers()) do
		removeEspBoxForPlayer(plr)
		removeLineForPlayer(plr)
	end
	destroyChinaHat()
	destroyPlayerTrail()
	clearSelfChams()
	restoreAllSmoke()
	restoreAllFlash()
	applyAntiSpectate(false)
	applyNoclipState(false)
	applyThirdPerson(false)
	applyDefusalNoRecoil(false)
	pcall(function()
		if workspace.CurrentCamera then
			workspace.CurrentCamera.FieldOfView=InitialCameraFov
		end
	end)
	pcall(function()
		local hum=LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
		if hum then
			hum.PlatformStand=false
			hum.AutoRotate=true
			hum.WalkSpeed=16
			if hum.UseJumpPower then hum.JumpPower=50 end
		end
	end)
	if State.FpsBoost then applyFpsBoost(false) end
	if State.PingOpt then applyPingOptimization(false) end
	setGameCrosshairHidden(false)
	if timeChangedByUser then pcall(function() Lighting.ClockTime=InitialClockTime end) end
	for _,g in ipairs({CircleGui,EspBoxGui,ArrayListGui,LinesGui,CustomCrosshairGui,HouseBtnGui}) do pcall(function() if g and g.Parent then g:Destroy() end end) end
	pcall(function() Window:Destroy() end)
end

UI.BtnUnload=UI.TabSettings:Button({Title=L("Unload"),Callback=unloadScript})

applyLanguageToUi=function()
	updateMainParagraphs()
	pcall(function() UI.TabMain:SetTitle(L("Main")) end)
	pcall(function() UI.TabCombat:SetTitle(L("Combat")) end)
	pcall(function() UI.TabVisuals:SetTitle(L("Visuals")) end)
	pcall(function() UI.TabMisc:SetTitle(L("Misc")) end)
	pcall(function() UI.TabPlayer:SetTitle(L("Player")) end)
	pcall(function() UI.TabSettings:SetTitle(L("Settings")) end)
	pcall(function() UI.ToggleSilentAim:SetTitle(L("SilentAim")) end)
	pcall(function() UI.ToggleSilentTeamCheck:SetTitle(L("SilentTeamCheck")) end)
	pcall(function() UI.DropSilentMode:SetTitle(L("SilentMode")) end)
	pcall(function() UI.SliderHitChance:SetTitle(L("HitChance")) end)
	pcall(function() UI.ToggleShowCircle:SetTitle(L("ShowCircle")) end)
	pcall(function() UI.PickerCircleColor:SetTitle(L("CircleColor")) end)
	pcall(function() UI.SliderCircleFill:SetTitle(L("CircleFill")) end)
	pcall(function() UI.SliderCircleSize:SetTitle(L("CircleSize")) end)
	pcall(function() UI.ToggleNoRecoil:SetTitle(L("NoRecoil")) end)
	pcall(function() UI.ToggleEspBox:SetTitle(L("EspBox")) end)
	pcall(function() UI.ToggleEspTeamCheck:SetTitle(L("EspTeamCheck")) end)
	pcall(function() UI.PickerEspBoxColor:SetTitle(L("EspBoxColor")) end)
	pcall(function() UI.ToggleShowNicknameEsp:SetTitle(L("ShowNicknameEsp")) end)
	pcall(function() UI.ToggleShowHpEsp:SetTitle(L("ShowHpEsp")) end)
	pcall(function() UI.ToggleShowGunEsp:SetTitle(L("ShowGunEsp")) end)
	pcall(function() UI.ToggleShowDistanceEsp:SetTitle(L("ShowDistanceEsp")) end)
	pcall(function() UI.PickerTextEspColor:SetTitle(L("TextEspColor")) end)
	pcall(function() UI.ToggleSelfChams:SetTitle(L("SelfChams")) end)
	pcall(function() UI.DropSelfChamsStyle:SetTitle(L("SelfChamsStyle")) end)
	pcall(function() UI.PickerSelfChamsColor:SetTitle(L("SelfChamsColor")) end)
	pcall(function() UI.ToggleChinaHat:SetTitle(L("ChinaHat")) end)
	pcall(function() UI.PickerChinaHatColor:SetTitle(L("ChinaHatColor")) end)
	pcall(function() UI.SliderChinaHatTransparency:SetTitle(L("ChinaHatTransparency")) end)
	pcall(function() UI.ToggleLandingCircle:SetTitle(L("LandingCircle")) end)
	pcall(function() UI.PickerLandingCircleColor:SetTitle(L("LandingCircleColor")) end)
	pcall(function() UI.ToggleTrail:SetTitle(L("Trail")) end)
	pcall(function() UI.PickerTrailColor:SetTitle(L("TrailColor")) end)
	pcall(function() UI.ToggleLines:SetTitle(L("Lines")) end)
	pcall(function() UI.PickerLinesColor:SetTitle(L("LinesColor")) end)
	pcall(function() UI.SliderLinesDistance:SetTitle(L("LinesDistance")) end)
	pcall(function() UI.ToggleInvisSmoke:SetTitle(L("InvisSmoke")) end)
	pcall(function() UI.ToggleNoFlash:SetTitle(L("NoFlash")) end)
	pcall(function() UI.ToggleArrayList:SetTitle(L("ArrayList")) end)
	pcall(function() UI.SliderTimeOfDay:SetTitle(L("TimeOfDay")) end)
	pcall(function() UI.ToggleFpsBoost:SetTitle(L("FpsBoost")) end)
	pcall(function() UI.TogglePingOpt:SetTitle(L("PingOpt")) end)
	pcall(function() UI.ToggleSpinbot:SetTitle(L("Spinbot")) end)
	pcall(function() UI.SliderSpinSpeed:SetTitle(L("SpinSpeed")) end)
	pcall(function() UI.ToggleThirdPerson:SetTitle(L("ThirdPerson")) end)
	pcall(function() UI.ToggleNoFreeze:SetTitle(L("NoFreeze")) end)
	pcall(function() UI.ToggleAntiSpectate:SetTitle(L("AntiSpectate")) end)
	pcall(function() UI.ToggleAutoWin:SetTitle(L("AutoWin")) end)
	pcall(function() UI.ToggleAspectRatio:SetTitle(L("AspectRatio")) end)
	pcall(function() UI.SliderAspectRatioValue:SetTitle(L("AspectRatioValue")) end)
	pcall(function() UI.ToggleCustomFov:SetTitle(L("CustomFov")) end)
	pcall(function() UI.SliderCustomFovValue:SetTitle(L("CustomFovValue")) end)
	pcall(function() UI.BtnInfiniteYield:SetTitle(L("InfiniteYield")) end)
	pcall(function() UI.ToggleCustomCrosshair:SetTitle(L("CustomCrosshair")) end)
	pcall(function() UI.ToggleSpinCustomCh:SetTitle(L("SpinCustomCrosshair")) end)
	pcall(function() UI.PickerCustomChColor:SetTitle(L("CustomChColor")) end)
	pcall(function() UI.SliderCustomChSize:SetTitle(L("CustomChSize")) end)
	pcall(function() UI.SliderCustomChSpeed:SetTitle(L("CustomChSpeed")) end)
	pcall(function() UI.SliderCustomChThick:SetTitle(L("CustomChThick")) end)
	pcall(function() UI.SliderWalkSpeed:SetTitle(L("WalkSpeed")) end)
	pcall(function() UI.SliderJumpPower:SetTitle(L("JumpPower")) end)
	pcall(function() UI.SliderFlySpeed:SetTitle(L("FlySpeed")) end)
	pcall(function() UI.ToggleFly:SetTitle(L("Fly")) end)
	pcall(function() UI.ToggleInfiniteJump:SetTitle(L("InfiniteJump")) end)
	pcall(function() UI.ToggleNoclip:SetTitle(L("Noclip")) end)
	pcall(function() UI.DropSoundsType:SetTitle(L("SoundsType")) end)
	pcall(function() UI.ToggleHitsounds:SetTitle(State.SoundsType=="Deadsound" and "Deadsounds" or "Hitsounds") end)
	pcall(function() UI.DropHitsoundType:SetTitle(L("HitsoundType")) end)
	pcall(function() UI.SliderSoundVolume:SetTitle(L("SoundVolume")) end)
	pcall(function() UI.DropLanguage:SetTitle(L("LangTitle")) end)
	pcall(function() UI.PickerThemeColor:SetTitle(L("ThemeColor")) end)
	pcall(function() UI.InputCfg:SetTitle(L("ConfigName")) end)
	pcall(function() UI.DropConfigs:SetTitle(L("SelectConfig")) end)
	pcall(function() UI.BtnSaveCfg:SetTitle(L("SaveCfg")) end)
	pcall(function() UI.BtnLoadCfg:SetTitle(L("LoadCfg")) end)
	pcall(function() UI.BtnDeleteCfg:SetTitle(L("DeleteCfg")) end)
	pcall(function() UI.BtnUnload:SetTitle(L("Unload")) end)
end

trackConn(Players.PlayerRemoving:Connect(function(plr)
	clearPlayerConns(plr)
	removeEspBoxForPlayer(plr)
	removeLineForPlayer(plr)
	lastDamagedByMe[plr]=nil
	if CurrentTarget==plr then CurrentTarget,CurrentTargetPart,CurrentTargetDist=nil,nil,0 end
end))

local lastCamLook,customChAngle,lastSpecScanClock,wasAirborne=nil,0,0,false
trackConn(RunService.RenderStepped:Connect(function(rawDt)
	if Unloaded then return end
	local dt=math.min(rawDt,0.05)

	frameCounter=frameCounter+1
	local now=tick()
	if (now-lastFpsClock)>=0.5 then
		currentFps=math.floor(frameCounter/(now-lastFpsClock)+0.5)
		frameCounter=0
		lastFpsClock=now
	end

	local cam=workspace.CurrentCamera
	if State.NoRecoil and cam then
		local curLook=cam.CFrame.LookVector
		if lastCamLook and not State.SilentAim and not State.AutoWin then
			local dy=curLook.Y-lastCamLook.Y
			if dy>0.004 and dy<0.22 and math.abs(curLook.X-lastCamLook.X)<0.04 then
				cam.CFrame=CFrame.new(cam.CFrame.Position,cam.CFrame.Position+Vector3.new(curLook.X,lastCamLook.Y,curLook.Z).Unit)
			end
		end
		lastCamLook=cam.CFrame.LookVector
	else
		lastCamLook=nil
	end

	if State.CustomCrosshair then
		if State.SpinCustomCrosshair and State.CustomChSpeed>0 then
			customChAngle=(customChAngle+(dt*State.CustomChSpeed*45))%360
			CustomChHolder.Rotation=customChAngle
		else
			customChAngle=0
			CustomChHolder.Rotation=0
		end
	else
		customChAngle=0
		CustomChHolder.Rotation=0
	end

	if State.NoFlash then
		for _,v in ipairs(Lighting:GetChildren()) do
			if v:IsA("ColorCorrectionEffect") or v:IsA("BlurEffect") then
				processFlashObject(v)
			end
		end
	end

	updateEspBoxes()
	updatePlayerLines()

	if (now-lastSpecScanClock)>=0.35 then
		lastSpecScanClock=now
		if State.ArrayList then updateArrayListHud() end
		if State.SelfChams then updateSelfChams() end
		if State.ChinaHat then updateChinaHat() end
		if State.TrailEnabled then updatePlayerTrail() end
		if State.InvisSmoke then updateInvisSmoke(true) end
		if State.NoFlash then updateNoFlash(true) end
	end
end))

trackConn(RunService.Heartbeat:Connect(function(rawDt)
	if Unloaded then return end
	local dt=math.min(rawDt,0.05)

	if timeChangedByUser and Lighting.ClockTime~=State.TimeOfDay then
		Lighting.ClockTime=State.TimeOfDay
	end

	local ch=LocalPlayer.Character
	if not ch then wasAirborne=false return end
	local hrp=ch:FindFirstChild("HumanoidRootPart")
	local hum=ch:FindFirstChildOfClass("Humanoid")

	if State.NoFreeze then
		applyNoFreeze(ch)
	end
	applyWalkAndJumpStats(ch)

	-- Landing Circle detection on touchdown
	if hum and hrp and hum.Health>0 then
		local inAir=(hum.FloorMaterial==Enum.Material.Air)
		if inAir then
			wasAirborne=true
		elseif wasAirborne then
			wasAirborne=false
			if State.LandingCircle then
				spawnLandingCircle(hrp.Position)
			end
		end
	else
		wasAirborne=false
	end

	if State.FlyEnabled and not State.AutoWin and hrp and hum and hum.Health>0 then
		local isFrozen=hrp.Anchored or (hum.WalkSpeed<=0.1 and not wasFlyingActive and not State.NoFreeze)
		if isFrozen then
			hrp.AssemblyLinearVelocity=Vector3.zero
			hrp.AssemblyAngularVelocity=Vector3.zero
		else
			wasFlyingActive=true
			local cam=workspace.CurrentCamera
			local moveDir=hum.MoveDirection
			local vel=Vector3.zero
			if cam and moveDir.Magnitude>0.05 then
				local camLook=cam.CFrame.LookVector
				local camRight=cam.CFrame.RightVector
				local flatLook=Vector3.new(camLook.X,0,camLook.Z)
				if flatLook.Magnitude>0.001 then flatLook=flatLook.Unit else flatLook=Vector3.zero end
				local flatRight=Vector3.new(camRight.X,0,camRight.Z)
				if flatRight.Magnitude>0.001 then flatRight=flatRight.Unit else flatRight=Vector3.zero end
				local forwardAmt=moveDir:Dot(flatLook)
				local rightAmt=moveDir:Dot(flatRight)
				local desired=(camLook*forwardAmt+flatRight*rightAmt)
				if desired.Magnitude>0.001 then
					vel=vel+desired.Unit*math.min(desired.Magnitude,1)*State.FlySpeed
				end
			end
			if UserInputService:IsKeyDown(Enum.KeyCode.Space) or hum.Jump then
				vel=vel+Vector3.new(0,State.FlySpeed,0)
			end
			if UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) or UserInputService:IsKeyDown(Enum.KeyCode.C) then
				vel=vel-Vector3.new(0,State.FlySpeed,0)
			end
			pcall(function()
				hum.PlatformStand=true
				hrp.AssemblyLinearVelocity=Vector3.zero
				hrp.AssemblyAngularVelocity=Vector3.zero
				if vel.Magnitude>0.01 then
					hrp.CFrame=hrp.CFrame+(vel*dt)
				end
			end)
		end
	elseif wasFlyingActive and not State.AutoWin then
		wasFlyingActive=false
		pcall(function()
			if hrp then
				hrp.AssemblyLinearVelocity=Vector3.zero
				hrp.AssemblyAngularVelocity=Vector3.zero
			end
			if hum then
				hum.PlatformStand=false
				hum:ChangeState(Enum.HumanoidStateType.GettingUp)
			end
		end)
	end

	if State.Spinbot and not State.AutoWin and hrp and hum and hum.Health>0 and not hrp.Anchored then
		hrp.CFrame=hrp.CFrame*CFrame.Angles(0,math.rad(State.SpinSpeed),0)
	end

	if State.AntiSpectate and not State.AutoWin and hrp and hum and hum.Health>0 and not hrp.Anchored then
		AntiSpecSavedCF=hrp.CFrame
		local rx=math.rad(math.random(-175,175))
		local ry=math.rad(math.random(-180,180))
		local rz=math.rad(math.random(-175,175))
		hrp.CFrame=(AntiSpecSavedCF+Vector3.new(0,-2500,0))*CFrame.Angles(rx,ry,rz)
	end
end))
