local ExperienceLoadingScript = script:FindFirstAncestor("ExperienceLoadingScript")
local parent = ExperienceLoadingScript.Parent

local RunService = game:GetService("RunService")
local MarketplaceService = game:GetService("MarketplaceService")
local ReplicatedFirst = game:GetService("ReplicatedFirst")
local GuiService = game:GetService("GuiService")
local TweenService = game:GetService("TweenService")

local SplashScreenManager = require(parent.SplashScreenManager).SplashScreenManager
local defineFastFlag = game:DefineFastFlag("LoadingRemoveRemoteCallErrorPrint", false)
local Create = require(parent.AppCommonLib).Create

local function FadeElements(instance, p, duration)
	duration = duration or 0.5
	if instance == nil then
		return
	end

	local tweenInfo = TweenInfo.new(duration, Enum.EasingStyle.Quad, Enum.EasingDirection.InOut)

	if instance:IsA("ImageLabel") or instance:IsA("ImageButton") then
		TweenService:Create(instance, tweenInfo, { ImageTransparency = p }):Play()
	end
	if instance:IsA("GuiObject") then
		TweenService:Create(instance, tweenInfo, { BackgroundTransparency = p }):Play()
	end
	if instance:IsA("TextLabel") or instance:IsA("TextBox") or instance:IsA("TextButton") then
		TweenService:Create(instance, tweenInfo, { TextTransparency = p }):Play()
	end
	for _, child in pairs(instance:GetChildren()) do
		FadeElements(child, p, duration)
	end
end

local class = {}

local bindableEvent = Instance.new("BindableEvent")
class.Finished = false
class.GameAssetInfo = nil
class.LoadingFinishedEvent = bindableEvent.Event

function class:GetGameName()
	if self.GameAssetInfo ~= nil then
		return self.GameAssetInfo.Name
	end
	return ""
end

function class:GetCreatorName()
	if self.GameAssetInfo ~= nil then
		return self.GameAssetInfo.Creator.Name
	end
	return ""
end

function class:IsReady()
	return self.Finished
end

function class:LoadAssetsAsync()
	spawn(function()
		while game.PlaceId <= 0 do
			wait()
		end

		local success, result = pcall(function()
			self.GameAssetInfo = MarketplaceService:GetProductInfoAsync(game.PlaceId)
		end)
		if not defineFastFlag and not success then
			print("LoadingScript->GameInfoProvider:LoadAssets:", result)
		end

		self.Finished = true
		bindableEvent:Fire()
	end)
end

local frame = Create("Frame")({
	Name = "VRLoadingScreenContainer",
	Size = UDim2.new(1, 0, 1, 0),
	BackgroundTransparency = 1,
	BackgroundColor3 = Color3.new(0, 0, 0),
})

local imageLabel = Create("ImageLabel")({
	Name = "LoadingBackground",
	Position = UDim2.new(0.25, 0, 0.25, 0),
	Size = UDim2.new(0.5, 0, 0.5, 0),
	Image = "rbxasset://textures/ui/LoadingScreen/BackgroundLight.png",
	ScaleType = Enum.ScaleType.Slice,
	SliceCenter = Rect.new(70, 70, 110, 110),
	BackgroundTransparency = 1,
	Parent = frame,
	ImageColor3 = Color3.new(0, 0, 0),
})

local rotation = 0
local imageLabel2 = Create("ImageLabel")({
	Name = "Spinner",
	Size = UDim2.new(0.25, 0, 0.25, 0),
	SizeConstraint = Enum.SizeConstraint.RelativeYY,
	Position = UDim2.new(0.375, 0, 0.325, 0),
	Image = "rbxasset://textures/ui/LoadingScreen/LoadingSpinner.png",
	BackgroundTransparency = 1,
	Parent = imageLabel,
})

local textLabel = Create("TextLabel")({
	Name = "LoadingText",
	Text = "Loading...",
	BackgroundTransparency = 1,
	Font = Enum.Font.SourceSans,
	FontSize = Enum.FontSize.Size60,
	Position = UDim2.new(0.5, 0, 0.2, 0),
	Parent = imageLabel,
	TextColor3 = Color3.new(77 / 255, 163 / 255, 224 / 255),
})

local textLabel2 = Create("TextLabel")({
	Name = "GameNameText",
	Text = "",
	BackgroundTransparency = 1,
	Font = Enum.Font.SourceSans,
	FontSize = Enum.FontSize.Size60,
	Size = UDim2.new(0.9, 0, 0.1, 0),
	Position = UDim2.new(0.05, 0, 0.65, 0),
	ClipsDescendants = true,
	Parent = imageLabel,
	TextColor3 = Color3.new(1 / 17, 237 / 255, 1),
})

local frame2 = Create("Frame")({
	Name = "CreatorTextContainer",
	Size = UDim2.new(0.9, 0, 0.1, 0),
	Position = UDim2.new(0.05, 0, 0.77, 0),
	BackgroundTransparency = 1,
	ClipsDescendants = true,
	Parent = imageLabel,
})

local xOffset = 0
local textLabel3 = Create("TextLabel")({
	Name = "CreatorText",
	Text = "",
	BackgroundTransparency = 1,
	Font = Enum.Font.SourceSans,
	FontSize = Enum.FontSize.Size42,
	Size = UDim2.new(1, 0, 1, 0),
	Parent = frame2,
	TextColor3 = Color3.new(1 / 17, 237 / 255, 1),
})

local flag = false
local flag2 = true
delay(2.5, function()
	flag2 = false
end)
local function UpdateLayout(p)
	if textLabel3.TextBounds.X < frame2.AbsoluteSize.X then
		textLabel3.Position = UDim2.new(0, 0, 0, 0)
		textLabel3.Size = UDim2.new(1, 0, 1, 0)
	elseif p ~= nil then
		textLabel3.Size = UDim2.new(0, textLabel3.TextBounds.X, 1, 0)
		if not flag2 then
			local difference = xOffset - p * 25
			if difference + textLabel3.AbsoluteSize.X < frame2.AbsoluteSize.X then
				flag2 = true
				spawn(function()
					local tweenInfo = TweenInfo.new(1, Enum.EasingStyle.Quad, Enum.EasingDirection.InOut)

					TweenService:Create(textLabel3, tweenInfo, { TextTransparency = 1 }):Play()
					wait(1.5)
					if flag then
						return
					end
					xOffset = 0
					TweenService:Create(textLabel3, tweenInfo, { TextTransparency = 0 }):Play()
					wait(1.5)
					flag2 = false
				end)
			else
				xOffset = difference
			end
		end
		textLabel3.Position = UDim2.new(0, xOffset, 0, 0)
	end

	if not textLabel2.TextFits then
		textLabel2.Size = UDim2.new(0.9, 0, 0.3, 0)
		textLabel2.Position = UDim2.new(0.05, 0, 0.5, 0)
		textLabel2.TextScaled = true
		textLabel2.TextWrapped = true

		imageLabel2.Position = UDim2.new(0.375, 0, 0.225, 0)
		textLabel.Position = UDim2.new(0.5, 0, 0.15, 0)
	end
end

local function CleanUp() -- 1 equivalent call inferred from this helper
	if flag then
		return
	end
	flag = true

	FadeElements(frame, 1, 2.5)
	wait(2.5)

	RunService:UnbindFromRenderStep("LoadingGui3D")
	frame.Parent = nil
end

local function OnGameInfoLoaded() -- 1 equivalent call inferred from this helper
	local text = class:GetCreatorName()
	if text and text ~= "" then
		text = string.format("By %s", tostring(text))
	end
	textLabel2.Text = class:GetGameName()
	textLabel3.Text = text
end

local function OnDefaultLoadingGuiRemoved() -- 2 equivalent calls inferred from this helper
	CleanUp() -- inferred equivalent call
end

local lastTime = tick()
RunService:BindToRenderStep("LoadingGui3D", Enum.RenderPriority.Last.Value, function()
	local now = tick()
	local elapsed = now - lastTime

	UpdateLayout(elapsed)

	local v = elapsed * 0.5 * 360
	rotation += v
	imageLabel2.Rotation = rotation

	lastTime = now
end)
UpdateLayout()

class:LoadAssetsAsync()
if class:IsReady() then
	OnGameInfoLoaded() -- inferred equivalent call
end
class.LoadingFinishedEvent:Connect(OnGameInfoLoaded)

if ReplicatedFirst:IsDefaultLoadingGuiRemoved() then
	OnDefaultLoadingGuiRemoved() -- inferred equivalent call
else
	ReplicatedFirst.RemoveDefaultLoadingGuiSignal:connect(OnDefaultLoadingGuiRemoved)
end

GuiService.ErrorMessageChanged:connect(function() end)

GuiService.UiMessageChanged:connect(function(_, _) end)

SplashScreenManager.addStatusChangeListener(function(flag)
	if flag then
		OnDefaultLoadingGuiRemoved() -- inferred equivalent call
	end
end)

return frame