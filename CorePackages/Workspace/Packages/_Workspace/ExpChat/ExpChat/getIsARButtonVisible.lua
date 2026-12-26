local ExpChat = script:FindFirstAncestor("ExpChat")
local parent = ExpChat.Parent
local ExpChatShared = require(parent.ExpChatShared)

local createPresetChatStore = require(ExpChat.Stores.GetPresetChatStore.createPresetChatStore)
local isChatRegionLocked = require(ExpChat.isChatRegionLocked)
local showChatEnabledUI = require(ExpChat.showChatEnabledUI)

local Flags = ExpChat.Flags
local FFlagExpChatTopBannerForPresetChatAccess = Flags.FFlagExpChatTopBannerForPresetChatAccess
local FFlagExpChatPresetChatEnabled = ExpChatShared.Flags.FFlagExpChatPresetChatEnabled

local function getIsARButtonVisible(p: string, flag: boolean, kind): boolean
	if isChatRegionLocked() then
		return false
	end

	if showChatEnabledUI(p) then
		return true
	end

	if FFlagExpChatPresetChatEnabled and FFlagExpChatTopBannerForPresetChatAccess then
		return flag and kind ~= "Disabled"
	end

	return false
end

return getIsARButtonVisible