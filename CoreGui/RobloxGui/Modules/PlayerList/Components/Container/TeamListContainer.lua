local CorePackages = game:GetService("CorePackages")

local parent = script.Parent.Parent.Parent

local React = require(CorePackages.Packages.React)
local RoactRodux = require(CorePackages.Packages.RoactRodux)
local SignalsReact = require(CorePackages.Packages.SignalsReact)
local PlayerList = require(CorePackages.Workspace.Packages.PlayerList)
local LeaderboardStore = require(CorePackages.Workspace.Packages.LeaderboardStore)
local PlayerIconInfoStore = require(CorePackages.Workspace.Packages.PlayerIconInfoStore)

local useLeaderboardStore = PlayerList.Hooks.useLeaderboardStore

local TeamListView = require(parent.Components.PresentationCommon.TeamListView)

local function TeamListContainer(props)
	local leaderboardStore = useLeaderboardStore()

	local getCount = leaderboardStore.getTeamList().getCount

	local signalState = SignalsReact.useSignalState(getCount)
	local teamPlayersCount = SignalsReact.useSignalState(props.teamData.players.getCount)

	local layoutOrder = SignalsReact.useSignalBinding(props.teamData.order)

	local showTeamEntry = React.useMemo(function(): boolean
		if props.teamData.name(false) == LeaderboardStore.SpecialNeutralTeamName then
			if signalState == 1 then
				return false
			elseif teamPlayersCount == 0 then
				return false
			end
		end
		return true
	end, { signalState, teamPlayersCount, props.teamData.name })

	local registerPlayerInstance, unregisterPlayerInstance = React.useMemo(function()
		if props.registerTeamInstance and props.teamId then
			local teamInstance = props.registerTeamInstance(props.teamId, props.teamData.order)
			return teamInstance.registerPlayerInstance, teamInstance.unregisterPlayerInstance
		end
		return nil, nil
	end, { props.registerTeamInstance, props.teamId, props.teamData })

	React.useEffect(function()
		return function()
			if props.unregisterTeamInstance and props.teamId then
				props.unregisterTeamInstance(props.teamId)
			end
		end
	end, { props.unregisterTeamInstance, props.teamId })

	return React.createElement(TeamListView, {
		layoutOrder = layoutOrder,
		showTeamEntry = showTeamEntry,
		teamPlayersCount = teamPlayersCount,
		entrySizeX = props.entrySizeX,
		teamData = props.teamData,
		playerIconInfos = props.playerIconInfos,
		playerRelationships = props.playerRelationships,
		setDropDownPlayerDimensionY = props.setDropDownPlayerDimensionY,
		registerPlayerInstance = registerPlayerInstance,
		unregisterPlayerInstance = unregisterPlayerInstance,
		setSelectedPlayerId = props.setSelectedPlayerId,
		isSmallTouchDevice = props.isSmallTouchDevice,
		isDirectionalPreferred = props.isDirectionalPreferred,
	})
end

local function mapStateToProps(data)
	return {
		isSmallTouchDevice = data.displayOptions.isSmallTouchDevice,
		isDirectionalPreferred = data.displayOptions.isTenFootInterface,

		playerIconInfo = data.playerIconInfo,
		playerRelationship = data.playerRelationship,
	}
end

return React.memo(RoactRodux.connect(mapStateToProps)(TeamListContainer))