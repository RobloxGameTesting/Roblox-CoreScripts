local Groups = script:FindFirstAncestor("Groups")
local parent = Groups.Parent

local Display = require(parent.Display)
local Responsive = require(parent.Responsive)
local Signals = require(parent.Signals)
local SharedFlags = require(parent.SharedFlags)
local FFlagEnableLuaCommunityList = SharedFlags.FFlagEnableLuaCommunityList
local FFlagEnableGroupOverviewPane = SharedFlags.FFlagEnableGroupOverviewPane

local function getIsCompactTouch(input)
	local viewportSize = Display.GetDisplayStore(false).getViewportSize(input)
	local preferredInputType = Responsive.GetInputModeStore(false).getPreferredInputType(input)
	return Responsive.getIsCompactTouch(viewportSize, preferredInputType)
end

local function getIsDirectionalInput(): boolean -- 2 equivalent calls inferred from this helper
	return Responsive.GetInputModeStore(false).getPreferredInputType(false) == Responsive.Input.Directional
end

local function getShouldUseLuaCommunityList()
	if not FFlagEnableLuaCommunityList then
		return false
	elseif getIsDirectionalInput() then -- inferred equivalent call
		return false
	end
	if FFlagEnableGroupOverviewPane then
		return true
	end

	return getIsCompactTouch(false)
end

local function getShouldOpenGroupOverviewPane()
	if not FFlagEnableGroupOverviewPane then
		return false
	elseif getIsDirectionalInput() then -- inferred equivalent call
		return false
	end

	return getIsCompactTouch(false)
end

local function isValidGroupId(p)
	return require(Groups.Common.getGroupSduiPageConfig).isValidGroupId(p)
end

return {
	getIsCompactTouch = getIsCompactTouch,
	getShouldOpenGroupOverviewPane = getShouldOpenGroupOverviewPane,
	getShouldUseLuaCommunityList = getShouldUseLuaCommunityList,
	isValidGroupId = isValidGroupId,
}