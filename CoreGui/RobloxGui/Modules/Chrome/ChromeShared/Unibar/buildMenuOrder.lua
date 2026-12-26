local Chrome = script:FindFirstAncestor("Chrome")

local CorePackages = game:GetService("CorePackages")

local Constants = require(script.Parent.Constants)
local InExperienceSideSheet = require(CorePackages.Workspace.Packages.InExperienceSideSheet)
local IntegrationIds = InExperienceSideSheet.Constants.IntegrationIds

local isConnectDropdownEnabled = require(Chrome.Integrations.Connect.isConnectDropdownEnabled)
local isSpatial = require(CorePackages.Workspace.Packages.AppCommonLib).isSpatial
local isTenFootInterface = require(CorePackages.Workspace.Packages.AppCommonLib).isTenFootInterface

local isInExperienceUIVREnabled = require(CorePackages.Workspace.Packages.SharedExperimentDefinition).isInExperienceUIVREnabled

local SharedFlags = require(CorePackages.Workspace.Packages.SharedFlags)
local FFlagEnableInExperienceAvatarSwitcher = SharedFlags.FFlagEnableInExperienceAvatarSwitcher
local isSideSheetEnabled = require(CorePackages.Workspace.Packages.InExperienceSideSheetUtils.isSideSheetEnabled)
local FFlagAddInviteFriendsIntegration = SharedFlags.FFlagAddInviteFriendsIntegration
local FFlagIntegrateTraversalHistoryInSideSheet = SharedFlags.FFlagIntegrateTraversalHistoryInSideSheet
local FFlagEnableInExperienceShop = SharedFlags.FFlagEnableInExperienceShop
local FFlagRemoveFriendsChatUnibarEntrypoints = SharedFlags.FFlagRemoveFriendsChatUnibarEntrypoints
local FFlagExpChatCanShowFriendsTab = SharedFlags.FFlagExpChatCanShowFriendsTab
local FFlagShowSwitchServerButton = SharedFlags.FFlagShowSwitchServerButton
local isPioneerLaunch = require(CorePackages.Workspace.Packages.PioneerUtils).isPioneerLaunch
local FFlagEnableSideSheetRobuxWidget = require(Chrome.Flags.FFlagEnableSideSheetRobuxWidget)
local FFlagSideSheetUnifiedMenuOrder = SharedFlags.FFlagSideSheetUnifiedMenuOrder

local traversal
if FFlagIntegrateTraversalHistoryInSideSheet then
	traversal = require(CorePackages.Workspace.Packages.CoreScriptsRoactCommon).Traversal
end

local fFlagAddTraversalHistory = if traversal then traversal.Flags.FFlagAddTraversalHistory else false

local function reorder(state, key: string, p: number) -- 28 equivalent calls inferred from this helper
	if state[key] ~= nil then
		state[key] = p
	end
end

local function removePioneerEntries(state) -- 2 equivalent calls inferred from this helper
	state[IntegrationIds.ConnectDropdown] = nil
	state[Constants.AVATAR_SWITCHER_ID] = nil
	state.emotes = nil
	state.traversal_history = nil
	state.camera_entrypoint = nil
	state.gallery = nil
end

local function buildMenuOrder()
	local v = isConnectDropdownEnabled()
		and not (FFlagRemoveFriendsChatUnibarEntrypoints and FFlagExpChatCanShowFriendsTab)

	local flag = not isSpatial() and not isTenFootInterface()
	local flag2 = not isInExperienceUIVREnabled or not isSpatial()

	local state = {
		RobuxWidget = if FFlagEnableSideSheetRobuxWidget and isSideSheetEnabled then 5 else nil,
		[IntegrationIds.InviteFriends] = if FFlagAddInviteFriendsIntegration then 10 else nil,
		[IntegrationIds.People] = 20,
		settings = 30,
		trust_and_safety = 40,
		[IntegrationIds.ConnectDropdown] = if v then 50 else nil,
		[Constants.AVATAR_SWITCHER_ID] = if FFlagEnableInExperienceAvatarSwitcher then 60 else nil,
		[Constants.SWITCH_SERVER_ID] = if FFlagShowSwitchServerButton or isPioneerLaunch() then 65 else nil,
		[Constants.IN_EXPERIENCE_SHOP_ID] = if FFlagEnableInExperienceShop then 70 else nil,
		leaderboard = 80,
		emotes = 90,
		backpack = 100,
		traversal_history = if fFlagAddTraversalHistory and FFlagIntegrateTraversalHistoryInSideSheet then 110 else nil,
		help = 120,
		camera_entrypoint = if flag2 then 130 else nil,
		gallery = 140,
		selfie_view = if flag2 then 150 else nil,
		music_entrypoint = if flag then 160 else nil,

		AccountUpsell = if isPioneerLaunch() then 170 else nil,
		[InExperienceSideSheet.Enums.ActionBinding.Leave] = 180,
		[InExperienceSideSheet.Enums.ActionBinding.Respawn] = 190,
	}

	if FFlagSideSheetUnifiedMenuOrder and isSideSheetEnabled then
		if isPioneerLaunch() then
			removePioneerEntries(state) -- inferred equivalent call
			reorder(state, "AccountUpsell", 185) -- inferred equivalent call
		end

		reorder(state, IntegrationIds.People, 20) -- inferred equivalent call
		reorder(state, IntegrationIds.ConnectDropdown, 30) -- inferred equivalent call
		reorder(state, IntegrationIds.InviteFriends, 40) -- inferred equivalent call
		reorder(state, "settings", 50) -- inferred equivalent call
		reorder(state, "leaderboard", 60) -- inferred equivalent call
		reorder(state, "emotes", 70) -- inferred equivalent call
		reorder(state, Constants.AVATAR_SWITCHER_ID, 80) -- inferred equivalent call
		reorder(state, "backpack", 90) -- inferred equivalent call
		reorder(state, Constants.IN_EXPERIENCE_SHOP_ID, 100) -- inferred equivalent call
		reorder(state, "gallery", 110) -- inferred equivalent call
		reorder(state, "camera_entrypoint", 120) -- inferred equivalent call
		reorder(state, "help", 130) -- inferred equivalent call
		reorder(state, "trust_and_safety", 140) -- inferred equivalent call
		reorder(state, "music_entrypoint", 150) -- inferred equivalent call
		reorder(state, "selfie_view", 160) -- inferred equivalent call
		reorder(state, Constants.SWITCH_SERVER_ID, 170) -- inferred equivalent call
		reorder(state, "traversal_history", 180) -- inferred equivalent call
		reorder(state, InExperienceSideSheet.Enums.ActionBinding.Leave, 190) -- inferred equivalent call
		reorder(state, InExperienceSideSheet.Enums.ActionBinding.Respawn, 200) -- inferred equivalent call
	elseif isPioneerLaunch() then
		removePioneerEntries(state) -- inferred equivalent call
		reorder(state, Constants.SWITCH_SERVER_ID, 200) -- inferred equivalent call
	elseif not isSideSheetEnabled then
		reorder(state, IntegrationIds.ConnectDropdown, 10) -- inferred equivalent call
		reorder(state, Constants.IN_EXPERIENCE_SHOP_ID, 20) -- inferred equivalent call
		reorder(state, "selfie_view", 30) -- inferred equivalent call
		reorder(state, Constants.AVATAR_SWITCHER_ID, 40) -- inferred equivalent call
		reorder(state, "music_entrypoint", 50) -- inferred equivalent call
		reorder(state, "camera_entrypoint", 60) -- inferred equivalent call
		reorder(state, "trust_and_safety", 70) -- inferred equivalent call

		state.respawn = 110

		state[IntegrationIds.InviteFriends] = nil
		state[IntegrationIds.People] = nil
		state.settings = nil
		state.traversal_history = nil
		state.help = nil
		state.gallery = nil
		state[InExperienceSideSheet.Enums.ActionBinding.Leave] = nil
		state[InExperienceSideSheet.Enums.ActionBinding.Respawn] = nil
		state[Constants.SWITCH_SERVER_ID] = nil
	end

	local menuOrder = {}
	for k in state do
		table.insert(menuOrder, k)
	end
	table.sort(menuOrder, function(a, b)
		return state[a] < state[b]
	end)

	return menuOrder
end

return buildMenuOrder