local AvatarExperienceAnalytics = script:FindFirstAncestor("AvatarExperienceAnalytics")
local parent = AvatarExperienceAnalytics.Parent

local CoreGui = game:GetService("CoreGui")
local Dash = require(parent.Dash)
local UnifiedEventLogConstants = require(script.Parent.Parent.UnifiedEventLogConstants)
local AvatarExperienceFlags = require(parent.AvatarExperienceFlags)
local FFlagAXMISEnableMultiShoppingUnifiedEvents = AvatarExperienceFlags.FFlagAXMISEnableMultiShoppingUnifiedEvents

local UnifiedEventLoggingUtils = {}

local function getParentScrollingFrames(instance, list) -- 1 equivalent call inferred from this helper
	if not list then
		list = {}
	end

	local scrollingFrame = instance:FindFirstAncestorWhichIsA("ScrollingFrame")
	if not scrollingFrame then
		return list
	end
	table.insert(list, scrollingFrame)
	return getParentScrollingFrames(scrollingFrame, list)
end

function UnifiedEventLoggingUtils.getUnifiedLoggingFieldName(text: string)
	local ATTRIBUTE_PREFIX = UnifiedEventLogConstants.ATTRIBUTE_PREFIX
	return text.sub(text, string.len(ATTRIBUTE_PREFIX) + 1, string.len(text))
end

function UnifiedEventLoggingUtils.isUnifiedLoggingAttribute(p: string)
	return Dash.startsWith(p, UnifiedEventLogConstants.ATTRIBUTE_PREFIX)
end

function UnifiedEventLoggingUtils.formatLookTypeAttribute(p: string): string
	return string.upper("LOOK_TYPE_" .. p)
end

if FFlagAXMISEnableMultiShoppingUnifiedEvents then
	function UnifiedEventLoggingUtils.getFieldsToSendFromInstanceAttributes(items)
		local fieldsToSend = {}
		if items then
			for k, item in items do
				if UnifiedEventLoggingUtils.isUnifiedLoggingAttribute(k) then
					local unifiedLoggingFieldName = UnifiedEventLoggingUtils.getUnifiedLoggingFieldName(k)
					fieldsToSend[unifiedLoggingFieldName] = item
				end
			end
		end

		return fieldsToSend
	end
end

function UnifiedEventLoggingUtils.getElementSizeAndPosition(guiObject)
	local x = guiObject.AbsolutePosition.X
	local y = guiObject.AbsolutePosition.Y

	local parentScrollingFrames = getParentScrollingFrames(guiObject) -- inferred equivalent call
	if parentScrollingFrames then
		for _, parentScrollingFrame in parentScrollingFrames do
			x += parentScrollingFrame.CanvasPosition.X
			y += parentScrollingFrame.CanvasPosition.Y
		end
	end

	return {
		elementSizeWidth = math.round(guiObject.AbsoluteSize.X),
		elementSizeHeight = math.round(guiObject.AbsoluteSize.Y),
		elementCoordinatesX = math.round(guiObject.AbsolutePosition.X),
		elementCoordinatesY = math.round(guiObject.AbsolutePosition.Y),
		elementRelativePositionX = math.round(x),
		elementRelativePositionY = math.round(y),
	}
end

function UnifiedEventLoggingUtils.getScreenSize(instance)
	local guiObject
	local screenGui = instance:FindFirstAncestorOfClass("ScreenGui")
	if screenGui and screenGui:IsA("ScreenGui") then
		guiObject = screenGui
	else
		local luaAppScreenGui = CoreGui:FindFirstChild("LuaAppScreenGui")

		local mainAppScreen_SurfaceGui
		if luaAppScreenGui then
			mainAppScreen_SurfaceGui = luaAppScreenGui:FindFirstChild("MainAppScreen_SurfaceGui")
		end

		if mainAppScreen_SurfaceGui and mainAppScreen_SurfaceGui:IsA("SurfaceGui") then
			guiObject = mainAppScreen_SurfaceGui
		end
	end

	return {
		screenSizeWidth = if guiObject and guiObject.AbsoluteSize then math.round(guiObject.AbsoluteSize.X) else nil,
		screenSizeHeight = if guiObject and guiObject.AbsoluteSize then math.round(guiObject.AbsoluteSize.Y) else nil,
	}
end

return UnifiedEventLoggingUtils