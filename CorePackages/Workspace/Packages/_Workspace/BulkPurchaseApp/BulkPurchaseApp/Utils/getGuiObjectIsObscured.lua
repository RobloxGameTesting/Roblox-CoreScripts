local CoreGui = game:GetService("CoreGui")
local BulkPurchaseApp = script:FindFirstAncestor("BulkPurchaseApp")
local parent = BulkPurchaseApp.Parent
local FIntAXGuiObjectIsObscuredPadding = require(BulkPurchaseApp.Flags.FIntAXGuiObjectIsObscuredPadding)
local FFlagFixBulkPurchaseTopBarObfuscation = require(parent.SharedFlags).FFlagFixBulkPurchaseTopBarObfuscation

local function isTransparentImageLabel(image) -- 1 equivalent call inferred from this helper
	return FFlagFixBulkPurchaseTopBarObfuscation and image:IsA("ImageLabel") and image.ImageTransparency == 1
end

local function hasDefaultTransparency(frame) -- 1 equivalent call inferred from this helper
	return FFlagFixBulkPurchaseTopBarObfuscation
		and frame.BackgroundTransparency == 0
		and frame:HasTag("gui-object-defaults")
		and not frame:HasTag("x-default-transparency")
end

local function getGuiObjectIsObscuredAtPosition(ancestor, x: number, y: number): boolean
	local guiObjectsAtPosition = CoreGui:GetGuiObjectsAtPosition(x, y)

	for _, frame in guiObjectsAtPosition do
		if
			not (
				(frame:IsA("Frame") or isTransparentImageLabel(frame)) -- inferred equivalent call
				and frame.Active == false
				and (frame.BackgroundTransparency == 1 or hasDefaultTransparency(frame)) -- inferred equivalent call
				or frame:IsDescendantOf(ancestor)
			)
		then
			return frame ~= ancestor
		end
	end

	return false
end

local function getGuiObjectIsObscured(guiObject)
	local absolutePosition = guiObject.AbsolutePosition
	local absoluteSize = guiObject.AbsoluteSize
	local position = absolutePosition + absoluteSize * 0.5

	local position2 = absolutePosition + absoluteSize
	local position3 = absolutePosition + Vector2.new(absoluteSize.X, 0)
	local position4 = absolutePosition + Vector2.new(0, absoluteSize.Y)
	local position5 = absolutePosition + absoluteSize * Vector2.new(math.random(1, 9) / 10, math.random(1, 9) / 10)
	return getGuiObjectIsObscuredAtPosition(guiObject, position.X, position.Y) or getGuiObjectIsObscuredAtPosition(
		guiObject,
		absolutePosition.X + FIntAXGuiObjectIsObscuredPadding,
		absolutePosition.Y + FIntAXGuiObjectIsObscuredPadding
	) or getGuiObjectIsObscuredAtPosition(
		guiObject,
		position4.X + FIntAXGuiObjectIsObscuredPadding,
		position4.Y - FIntAXGuiObjectIsObscuredPadding
	) or getGuiObjectIsObscuredAtPosition(
		guiObject,
		position3.X - FIntAXGuiObjectIsObscuredPadding,
		position3.Y + FIntAXGuiObjectIsObscuredPadding
	) or getGuiObjectIsObscuredAtPosition(
		guiObject,
		position2.X - FIntAXGuiObjectIsObscuredPadding,
		position2.Y - FIntAXGuiObjectIsObscuredPadding
	) or getGuiObjectIsObscuredAtPosition(guiObject, math.floor(position5.X), math.floor(position5.Y))
end
return getGuiObjectIsObscured