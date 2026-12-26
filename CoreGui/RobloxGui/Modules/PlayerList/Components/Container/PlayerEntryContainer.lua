local CorePackages = game:GetService("CorePackages")

local Package = script.Parent.Parent.Parent

local React = require(CorePackages.Packages.React)
local RoactRodux = require(CorePackages.Packages.RoactRodux)
local SignalsReact = require(CorePackages.Packages.SignalsReact)
local PlayerList = require(CorePackages.Workspace.Packages.PlayerList)
local LeaderboardStore = require(CorePackages.Workspace.Packages.LeaderboardStore)
local SharedFlags = require(CorePackages.Workspace.Packages.SharedFlags)
local PlayerIconInfoStore = require(CorePackages.Workspace.Packages.PlayerIconInfoStore)

local useLeaderboardStore = PlayerList.Hooks.useLeaderboardStore

local PlayerEntryView = require(Package.Components.PresentationCommon.PlayerEntryView)
local ClosePlayerDropDown = require(Package.Actions.ClosePlayerDropDown)
local OpenPlayerDropDown = require(Package.Actions.OpenPlayerDropDown)
local FFlagReplacePlayerIconRoduxWithSignal = SharedFlags.FFlagReplacePlayerIconRoduxWithSignal

local playerIconInfoStore =
	if FFlagReplacePlayerIconRoduxWithSignal then PlayerIconInfoStore.PlayerIconInfoStore else nil

local function PlayerEntryContainer(props)
	local leaderboardStore = useLeaderboardStore()

	local playerIconInfo

	if FFlagReplacePlayerIconRoduxWithSignal then
		local playerIconInfoReactive = playerIconInfoStore.getPlayerIconInfoReactive(props.player.UserId)
		playerIconInfo = SignalsReact.useSignalState(playerIconInfoReactive)
	else
		playerIconInfo = props.playerIconInfo
	end

	local gameStatsList = leaderboardStore.getGameStatsList()
	local playerEntry = leaderboardStore.getPlayerEntry(props.player, false)

	if playerEntry then
		return (React.createElement(PlayerEntryView, {
			playerData = playerEntry,
			gameStats = gameStatsList,
			size = props.size,
			entrySizeX = props.entrySizeX,
			layoutOrder = props.layoutOrder,
			player = props.player,
			titlePlayerEntry = props.titlePlayerEntry,
			playerIconInfo = playerIconInfo,
			playerRelationship = props.playerRelationship,
			dropdownOpen = props.dropdownOpen,
			selectedPlayer = props.selectedPlayer,
			openDropdown = props.openDropdown,
			closeDropdown = props.closeDropdown,
			setDropDownPlayerDimensionY = props.setDropDownPlayerDimensionY,
			registerPlayerInstance = props.registerPlayerInstance,
			unregisterPlayerInstance = props.unregisterPlayerInstance,
			setSelectedPlayerId = props.setSelectedPlayerId,
			isSmallTouchDevice = props.isSmallTouchDevice,
			isDirectionalPreferred = props.isDirectionalPreferred,
		}))
	end
	return nil
end

local function mapStateToProps(props)
	return {
		selectedPlayer = props.playerDropDown.selectedPlayer,
		dropdownOpen = props.playerDropDown.isVisible,

		isSmallTouchDevice = props.displayOptions.isSmallTouchDevice,
		isDirectionalPreferred = props.displayOptions.isTenFootInterface,
	}
end

local function mapDispatchToProps(callback)
	return {
		closeDropdown = function()
			return callback(ClosePlayerDropDown())
		end,
		openDropdown = function(p)
			return callback(OpenPlayerDropDown(p))
		end,
	}
end

return React.memo(RoactRodux.connect(mapStateToProps, mapDispatchToProps)(PlayerEntryContainer))