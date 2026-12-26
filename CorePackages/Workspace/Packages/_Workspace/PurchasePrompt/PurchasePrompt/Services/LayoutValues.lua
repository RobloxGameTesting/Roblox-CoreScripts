local Package = script.Parent.Parent

local createSignal = require(Package.Misc.createSignal)
local strict = require(Package.strict)

local function makeImageData(p, sliceCenter) -- 25 equivalent calls inferred from this helper
	return {
		Path = "rbxasset://textures/" .. p,
		SliceCenter = sliceCenter,
	}
end

local LayoutValues = {}
function LayoutValues.__tostring(): string
	return "Service(LayoutValues)"
end

function LayoutValues.new(p)
	local self = {}
	setmetatable(self, { __index = LayoutValues })

	self.signal = createSignal()
	self.layout = self:generate(p)

	return self
end

function LayoutValues:update(p)
	self.layout = self:generate(p)
	self.signal:fire(self.layout)
end

function LayoutValues:generate(flag)
	local v = if flag then 3 else 1
	local buttonHeight = 44 * v
	local yOffset = 30 * v

	local v2 = 6 * v

	local v3 = 16 * v

	local xOffset = 210 * v
	local yOffset2 = 106 * v

	local horizontalPadding = 25 * v
	local v4 = 2 * v
	local xOffset2 = 64 * v
	local yOffset3 = 64 * v

	local xOffset3 = xOffset2 + 2 * v4
	local yOffset4 = yOffset3 + 2 * v4

	local xOffset4 = xOffset3 + 2 * horizontalPadding
	local yOffset5 = yOffset4 + 2 * horizontalPadding
	local v5 = {
		AdditionalDetailsLabel = UDim2.new(1, 0, 0, yOffset),

		ItemPreview = UDim2.new(0, xOffset2, 0, yOffset3),
		ItemPreviewWhiteFrame = UDim2.new(0, xOffset3, 0, yOffset4),
		ItemPreviewContainerFrame = UDim2.new(0, xOffset4, 0, yOffset5),

		HorizontalPadding = horizontalPadding,
		ProductDescription = UDim2.new(0, xOffset, 0, yOffset2),
		ProductDescriptionPaddingTop = 18 * v,

		RobuxIconContainerFrame = UDim2.new(
			0,
			v3 + v2,
			0,
			v3 + 2 * v2
		),
		RobuxIcon = UDim2.new(0, v3, 0, v3),
		PriceTextLabel = UDim2.new(
			0,
			xOffset - (v3 + v2),
			0,
			v3
		),

		PurchasingAnimation = UDim2.new(0, 96 * v, 0, 20 * v),

		ButtonIconPadding = 3 * v,

		ButtonIconYOffset = 2 * v,

		ButtonHeight = buttonHeight,
		Dialog = UDim2.new(
			0,
			xOffset4 + xOffset,
			0,
			math.max(yOffset5, yOffset2) + yOffset + buttonHeight
		),
	}

	local v6 = {
		Default = 18 * v,
		ProductDescription = 18 * v,
		Button = 24 * v,
		AdditionalDetails = 14 * v,
		Purchasing = 36 * v,
	}

	local v7 = { PriceLabel = Color3.new(1, 1, 1) }

	local v8 = {}
	v8.PromptBackground = flag and makeImageData("ui/PurchasePrompt/PurchasePromptBG@2x.png", Rect.new(17, 17, 19, 19)) -- inferred equivalent call
		or makeImageData("ui/PurchasePrompt/PurchasePromptBG.png", Rect.new(8, 9, 10, 10)) -- inferred equivalent call
	v8.InProgressBackground = flag and makeImageData("ui/PurchasePrompt/LoadingBG@2x.png", Rect.new(17, 17, 19, 19)) -- inferred equivalent call
		or makeImageData("ui/PurchasePrompt/LoadingBG.png", Rect.new(9, 9, 11, 11)) -- inferred equivalent call

	v8.ButtonUpLeft = flag and makeImageData("ui/PurchasePrompt/LeftButton@2x.png", Rect.new(18, 5, 20, 7)) -- inferred equivalent call
		or makeImageData("ui/PurchasePrompt/LeftButton.png", Rect.new(8, 3, 10, 4)) -- inferred equivalent call
	v8.ButtonDownLeft = flag and makeImageData("ui/PurchasePrompt/LeftButtonDown@2x.png", Rect.new(18, 5, 20, 7)) -- inferred equivalent call
		or makeImageData("ui/PurchasePrompt/LeftButtonDown.png", Rect.new(8, 3, 10, 4)) -- inferred equivalent call
	v8.ButtonUpRight = flag and makeImageData("ui/PurchasePrompt/RightButton@2x.png", Rect.new(3, 5, 5, 7)) -- inferred equivalent call
		or makeImageData("ui/PurchasePrompt/RightButton.png", Rect.new(2, 3, 3, 4)) -- inferred equivalent call
	v8.ButtonDownRight = flag and makeImageData("ui/PurchasePrompt/RightButtonDown@2x.png", Rect.new(3, 5, 5, 7)) -- inferred equivalent call
		or makeImageData("ui/PurchasePrompt/RightButtonDown.png", Rect.new(2, 3, 3, 4)) -- inferred equivalent call
	v8.ButtonUp = flag and makeImageData("ui/PurchasePrompt/SingleButton@2x.png", Rect.new(18, 5, 20, 7)) -- inferred equivalent call
		or makeImageData("ui/PurchasePrompt/SingleButton.png", Rect.new(8, 3, 10, 4)) -- inferred equivalent call
	v8.ButtonDown = flag and makeImageData("ui/PurchasePrompt/SingleButtonDown@2x.png", Rect.new(18, 5, 20, 7)) -- inferred equivalent call
		or makeImageData("ui/PurchasePrompt/SingleButtonDown.png", Rect.new(8, 3, 10, 4)) -- inferred equivalent call

	v8.PremiumIcon = makeImageData("ui/PurchasePrompt/Premium.png") -- inferred equivalent call

	v8.RobuxIcon = flag and makeImageData("ui/common/robux_small@2x.png") or makeImageData("ui/common/robux_small.png") -- inferred equivalent call

	v8.ErrorIcon = flag and makeImageData("ui/ErrorIcon.png") or makeImageData("ui/ErrorIcon.png") -- inferred equivalent call

	v8.ButtonA = flag and makeImageData("ui/Settings/Help/AButtonDark@2x.png") -- inferred equivalent call
		or makeImageData("ui/Settings/Help/AButtonDark.png") -- inferred equivalent call

	v8.ButtonB = flag and makeImageData("ui/Settings/Help/BButtonDark@2x.png") -- inferred equivalent call
		or makeImageData("ui/Settings/Help/BButtonDark.png") -- inferred equivalent call

	local result = strict({
		Size = strict(v5, "LayoutValues.Size"),
		TextSize = strict(v6, "LayoutValues.TextSize"),
		TextColor = strict(v7, "LayoutValues.TextColor"),
		Image = strict(v8, "LayoutValues.Image"),
	}, "LayoutValues")

	return result
end

return LayoutValues