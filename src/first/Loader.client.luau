-- The very first thing on screen: a night sky with the logo while the game loads. The title screen (Intro) takes over.
local Players = game:GetService("Players")
local ReplicatedFirst = game:GetService("ReplicatedFirst")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")

local TIPS = {
	"Every 10th roll is lucky. Every 100th is a Rainbow Roll.",
	"Ride your hover board with Q. It glides over water too!",
	"Each island hides a treasure chest and three lost stars.",
	"Pets fight on their own. Tap monsters to help them.",
	"Giants drop Boss Shards. Use them to enchant your pets.",
	"Fish bite at every shore, pond and pier.",
	"Going back to an old island makes its rarest pets easier to find.",
	"Five identical pets fuse into a Shiny one.",
}
local rgb = Color3.fromRGB
local gui = Instance.new("ScreenGui")
gui.Name = "Loader"
gui.IgnoreGuiInset = true
gui.DisplayOrder = 100
gui.ResetOnSpawn = false
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling

local function make(class, props, parent)
	local object = Instance.new(class)
	if object:IsA("GuiObject") then
		object.BorderSizePixel = 0
	end
	for key, value in props do
		object[key] = value
	end
	object.Parent = parent
	return object
end
local sky = make("Frame", { Name = "Sky", BackgroundColor3 = Color3.new(1, 1, 1), Size = UDim2.fromScale(1, 1) }, gui)
make(
	"UIGradient",
	{ Rotation = 90, Color = ColorSequence.new({ ColorSequenceKeypoint.new(0, rgb(26, 16, 66)), ColorSequenceKeypoint.new(0.6, rgb(74, 40, 140)), ColorSequenceKeypoint.new(1, rgb(214, 92, 170)) }) },
	sky
)
local stars = {}
local spots = Random.new(7)
for i = 1, 60 do
	local size = spots:NextInteger(2, 6)
	stars[i] = make("Frame", {
		Name = "Star",
		BackgroundColor3 = Color3.new(1, 1, 1),
		Position = UDim2.fromScale(spots:NextNumber(), spots:NextNumber(0, 0.8)),
		Size = UDim2.fromOffset(size, size),
	}, sky)
	make("UICorner", { CornerRadius = UDim.new(1, 0) }, stars[i])
end
local title = make("TextLabel", {
	Name = "Title",
	BackgroundTransparency = 1,
	AnchorPoint = Vector2.new(0.5, 0.5),
	Position = UDim2.fromScale(0.5, 0.4),
	Size = UDim2.fromScale(0.8, 0.2),
	Text = "STARFALL ISLES",
	TextScaled = true,
	FontFace = Font.fromEnum(Enum.Font.FredokaOne),
	TextColor3 = Color3.new(1, 1, 1),
}, sky)
make("UIStroke", { Thickness = 6, Color = rgb(40, 18, 84) }, title)
make("UIGradient", { Rotation = 90, Color = ColorSequence.new(rgb(255, 250, 210), rgb(255, 184, 44)) }, title)
local back = make("Frame", { Name = "Bar", BackgroundColor3 = rgb(24, 12, 56), AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.6), Size = UDim2.new(0.42, 0, 0, 28) }, sky)
make("UICorner", { CornerRadius = UDim.new(1, 0) }, back)
make("UIStroke", { Thickness = 4, Color = rgb(255, 232, 170) }, back)
local fill = make("Frame", { Name = "Fill", BackgroundColor3 = rgb(255, 196, 60), Size = UDim2.fromScale(0.05, 1) }, back)
make("UICorner", { CornerRadius = UDim.new(1, 0) }, fill)
make("UIGradient", { Rotation = 90, Color = ColorSequence.new(rgb(255, 250, 220), rgb(255, 150, 30)) }, fill)
local tip = make("TextLabel", {
	Name = "Tip",
	BackgroundTransparency = 1,
	AnchorPoint = Vector2.new(0.5, 0.5),
	Position = UDim2.fromScale(0.5, 0.7),
	Size = UDim2.new(0.8, 0, 0, 30),
	Text = TIPS[1],
	TextSize = 20,
	TextWrapped = true,
	FontFace = Font.new(Font.fromEnum(Enum.Font.Nunito).Family, Enum.FontWeight.ExtraBold),
	TextColor3 = rgb(236, 222, 255),
}, sky)
gui.Parent = Players.LocalPlayer:WaitForChild("PlayerGui")
ReplicatedFirst:RemoveDefaultLoadingScreen()

local twinkle = RunService.RenderStepped:Connect(function()
	local clock = os.clock()
	for i, star in stars do
		star.BackgroundTransparency = 0.45 + math.sin(clock * (1 + i % 4 * 0.5) + i) * 0.4
	end
end)
local function progress(value)
	TweenService:Create(fill, TweenInfo.new(0.4), { Size = UDim2.fromScale(value, 1) }):Play()
end
task.spawn(function()
	local at = math.random(1, #TIPS)
	while gui.Parent do
		tip.Text = TIPS[at]
		at = at % #TIPS + 1
		task.wait(3.5)
	end
	twinkle:Disconnect()
end)
progress(0.3)
if not game:IsLoaded() then
	game.Loaded:Wait()
end
progress(0.6)
local started = os.clock()
while not workspace:GetAttribute("LandReady") and os.clock() - started < 30 do
	task.wait(0.2)
end
progress(0.85)
while not gui:GetAttribute("ClientReady") and os.clock() - started < 45 do
	task.wait(0.1)
end
progress(1)
task.wait(0.45)
gui:SetAttribute("Done", true)
-- the title screen removes this; if anything goes wrong there, it must not stay in the way
task.wait(8)
if gui.Parent then
	gui:Destroy()
end
