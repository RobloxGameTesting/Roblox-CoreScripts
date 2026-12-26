local CorePackages = game:GetService("CorePackages")
local CoreGui = game:GetService("CoreGui")
local RunService = game:GetService("RunService")

local Roact = require(CorePackages.Packages.Roact)
local RoactRodux = require(CorePackages.Packages.RoactRodux)
local UIBlox = require(CorePackages.Packages.UIBlox)
local Images = UIBlox.App.ImageSet.Images

local WatermarkComponent = Roact.PureComponent:extend("WatermarkComponent")
local PolicyService = game:GetService("PolicyService")

function WatermarkComponent:init()
	local function UpdateWatermarkVisibility()
		self:setState({
			watermarkVisible = not RunService:IsStudio()
				and PolicyService.IsLuobuServer == Enum.TriStateBoolean.True
				and PolicyService.LuobuWhitelisted == Enum.TriStateBoolean.False,
		})
	end

	PolicyService:GetPropertyChangedSignal("IsLuobuServer"):connect(function()
		UpdateWatermarkVisibility()
	end)

	PolicyService:GetPropertyChangedSignal("LuobuWhitelisted"):connect(function()
		UpdateWatermarkVisibility()
	end)

	self:setState({
		absoluteSize = Vector2.new(0, 0),
		watermarkVisible = false,
	})

	function self.onAbsoluteSizeChange(guiObject)
		self:setState({ absoluteSize = guiObject.AbsoluteSize })
	end

	UpdateWatermarkVisibility()
end

function WatermarkComponent:render()
	local function CalculateRotatedFrameWidth() -- 3 equivalent calls inferred from this helper
		return self.state.absoluteSize.X * 0.9681476403781077 + self.state.absoluteSize.Y * 0.25038000405444144
	end

	local function CalculateRotatedFrameHeight() -- 3 equivalent calls inferred from this helper
		return self.state.absoluteSize.Y * 0.9681476403781077 + self.state.absoluteSize.X * 0.25038000405444144
	end

	local function CreateGridItems()
		local rounded = math.ceil(CalculateRotatedFrameWidth() / 450) -- inferred equivalent call
		local rounded2 = math.ceil(CalculateRotatedFrameHeight() / 450) -- inferred equivalent call
		local children = {}
		for i = 0, rounded2 - 1 do
			for j = 0, rounded - 1 do
				table.insert(
					children,
					Roact.createElement("TextLabel", {
						BackgroundTransparency = 1,
						TextTransparency = 0.75,
						Text = "仅用于测试，\n非正式发表。",
						TextSize = 30,
						TextColor3 = Color3.new(1, 1, 1),
						Size = UDim2.new(0, 225, 0, 225),
						Position = UDim2.new(0, j * 450, 0, i * 450),
					})
				)

				table.insert(
					children,
					Roact.createElement("TextLabel", {
						BackgroundTransparency = 1,
						TextTransparency = 0.91,
						Text = "仅用于测试，\n非正式发表。",
						TextSize = 30,
						TextColor3 = Color3.new(0, 0, 0),
						Size = UDim2.new(0, 225, 0, 225),
						Position = UDim2.new(0, j * 450 + 1, 0, i * 450 + 1),
					})
				)

				table.insert(
					children,
					Roact.createElement("TextLabel", {
						BackgroundTransparency = 1,
						TextTransparency = 0.75,
						Text = "仅用于测试，\n非正式发表。",
						TextSize = 30,
						TextColor3 = Color3.new(1, 1, 1),
						Size = UDim2.new(0, 225, 0, 225),
						Position = UDim2.new(0, j * 450 + 225, 0, i * 450 + 225),
					})
				)

				table.insert(
					children,
					Roact.createElement("TextLabel", {
						BackgroundTransparency = 1,
						TextTransparency = 0.91,
						Text = "仅用于测试，\n非正式发表。",
						TextSize = 30,
						TextColor3 = Color3.new(0, 0, 0),
						Size = UDim2.new(0, 225, 0, 225),
						Position = UDim2.new(0, j * 450 + 226, 0, i * 450 + 226),
					})
				)
			end
		end

		return children
	end

	return self.state.watermarkVisible and Roact.createElement("ScreenGui", {
		IgnoreGuiInset = true,
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
		AutoLocalize = false,

		DisplayOrder = 10,

		[Roact.Change.AbsoluteSize] = self.onAbsoluteSizeChange,
	}, {
		FullScreenFrame = Roact.createElement("Frame", {
			BackgroundTransparency = 1,
			Size = UDim2.new(0, CalculateRotatedFrameWidth(), 0, CalculateRotatedFrameHeight()), -- inferred equivalent call
			Position = UDim2.new(
				0,
				(self.state.absoluteSize.X - CalculateRotatedFrameWidth()) * 0.5, -- inferred equivalent call
				0,
				(self.state.absoluteSize.Y - CalculateRotatedFrameHeight()) * 0.5 -- inferred equivalent call
			),
			Rotation = 14.5,
		}, CreateGridItems()),
	}) or nil
end

return WatermarkComponent