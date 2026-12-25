-- The title screen: the camera drifts around the harbour town until the player presses PLAY.
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Kit = require(script.Parent.Kit)
local Sound = require(script.Parent.Sound)

local Intro = {}
local C = Kit.Colors
local make = Kit.make

function Intro.start()
	local screens = Players.LocalPlayer:WaitForChild("PlayerGui")
	local loader = screens:FindFirstChild("Loader")
	if not loader then
		return -- nothing to take over from, so straight into the game
	end
	local root, gui = Kit.screen("Intro", 60)
	local hidden = {}
	local function hide(screen)
		if screen:IsA("ScreenGui") and screen ~= gui and screen ~= loader and screen.Enabled then
			screen.Enabled = false
			table.insert(hidden, screen)
		end
	end
	for _, screen in screens:GetChildren() do
		hide(screen)
	end
	local late = screens.ChildAdded:Connect(hide)

	-- the logo
	local logo = make("Frame", { Name = "Logo", BackgroundTransparency = 1, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.3), Size = UDim2.fromOffset(900, 260) }, root)
	Kit.icon(logo, "star", { size = UDim2.fromOffset(250, 250), anchor = Vector2.new(0.5, 0.5), pos = UDim2.new(0.5, 0, 0.5, -52), rotation = -8, z = 1 })
	local big =
		Kit.label(logo, { name = "Top", text = "STARFALL", height = 120, stroke = 10, edge = Color3.fromRGB(58, 22, 110), size = UDim2.new(1, 0, 0, 130), pos = UDim2.fromOffset(0, 74), z = 3 })
	make("UIGradient", { Rotation = 90, Color = ColorSequence.new(Color3.fromRGB(255, 252, 220), Color3.fromRGB(255, 176, 34)) }, big)
	local small =
		Kit.label(logo, { name = "Bottom", text = "ISLES", height = 74, stroke = 8, edge = Color3.fromRGB(16, 48, 110), size = UDim2.new(1, 0, 0, 80), pos = UDim2.fromOffset(0, 184), z = 3 })
	make("UIGradient", { Rotation = 90, Color = ColorSequence.new(Color3.fromRGB(214, 250, 255), Color3.fromRGB(64, 176, 255)) }, small)
	local logoScale = make("UIScale", { Scale = 0.4 }, logo)

	local playing = false
	local function play()
		playing = true
	end
	local button = Kit.button(root, {
		name = "PlayButton",
		text = "PLAY",
		height = 56,
		radius = 34,
		glint = true,
		piece = "hero",
		color = C.green,
		size = UDim2.fromOffset(330, 104),
		anchor = Vector2.new(0.5, 0.5),
		pos = UDim2.fromScale(0.5, 0.74),
		onClick = play,
	})
	button.label.UIStroke.Thickness = 5
	Kit.label(root, { name = "Hint", text = "Roll. Collect. Sail to the edge of everything.", height = 22, stroke = 3.4, size = UDim2.new(1, 0, 0, 30), pos = UDim2.fromScale(0, 0.86) })

	-- a slow flight around the plaza
	local camera = workspace.CurrentCamera
	local began = os.clock()
	RunService:BindToRenderStep("IntroCamera", Enum.RenderPriority.Camera.Value + 2, function()
		local t = os.clock() - began
		local angle = 0.5 + t * 0.07
		local eye = Vector3.new(math.sin(angle) * 118, 34 + math.sin(t * 0.2) * 6, math.cos(angle) * 118)
		camera.CFrame = CFrame.lookAt(eye, Vector3.new(0, 15, 0))
		local beat = 1 + math.sin(t * 2.6) * 0.012
		logoScale.Scale = math.min(1, 0.4 + t * 2) * beat
	end)
	loader:SetAttribute("ClientReady", true)
	while not loader:GetAttribute("Done") and loader.Parent do
		task.wait(0.05)
	end
	began = os.clock()
	local sky = loader:FindFirstChild("Sky")
	if sky then
		Kit.tween(sky, { Position = UDim2.fromScale(0, -1.1) }, TweenInfo.new(0.7, Enum.EasingStyle.Quint, Enum.EasingDirection.In))
		task.wait(0.7)
	end
	loader:Destroy()

	local key = UserInputService.InputBegan:Connect(function(input)
		if input.KeyCode == Enum.KeyCode.Return or input.KeyCode == Enum.KeyCode.Space or input.KeyCode == Enum.KeyCode.ButtonA then
			play()
		end
	end)
	while not playing do
		task.wait(0.05)
	end
	key:Disconnect()
	late:Disconnect()
	Sound.play("portal")
	local flash = make("Frame", {
		Name = "Flash",
		BackgroundColor3 = C.white,
		BackgroundTransparency = 1,
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.new(1, 0, 1, 200),
		ZIndex = 20,
	}, root)
	Kit.tween(flash, { BackgroundTransparency = 0 }, TweenInfo.new(0.3))
	task.wait(0.3)
	RunService:UnbindFromRenderStep("IntroCamera")
	for _, screen in hidden do
		screen.Enabled = true
	end
	logo.Visible, button.frame.Visible, root.Hint.Visible = false, false, false
	Kit.tween(flash, { BackgroundTransparency = 1 }, TweenInfo.new(0.5))
	task.wait(0.5)
	gui:Destroy()
end

return Intro
