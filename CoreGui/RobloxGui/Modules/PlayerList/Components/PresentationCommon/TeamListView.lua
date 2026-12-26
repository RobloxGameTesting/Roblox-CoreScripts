local CorePackages = game:GetService("CorePackages")

local parent = script.Parent.Parent
local parent2 = parent.Parent

local React = require(CorePackages.Packages.React)
local UIBlox = require(CorePackages.Packages.UIBlox)
local PlayerList = require(CorePackages.Workspace.Packages.PlayerList)
local LeaderboardStore = require(CorePackages.Workspace.Packages.LeaderboardStore)

local useLayoutValues = PlayerList.Common.useLayoutValues
local useStyle = UIBlox.Core.Style.useStyle

local PlayerEntryContainer = require(parent2.Components.Container.PlayerEntryContainer)
local TeamEntryContainer = require(parent2.Components.Container.TeamEntryContainer)

local SharedFlags = require(CorePackages.Workspace.Packages.SharedFlags)
local FFlagReplacePlayerIconRoduxWithSignal = SharedFlags.FFlagReplacePlayerIconRoduxWithSignal

local PlayerIconInfoStore = require(CorePackages.Workspace.Packages.PlayerIconInfoStore)
local playerIconInfoStore = PlayerIconInfoStore.PlayerIconInfoStore

local function TeamListView(props)
	local layoutValues = useLayoutValues()
	local style = useStyle()

	local children = {}

	children.UIListLayout = React.createElement("UIListLayout", {
		SortOrder = Enum.SortOrder.LayoutOrder,
		FillDirection = Enum.FillDirection.Vertical,
		VerticalAlignment = Enum.VerticalAlignment.Top,
		HorizontalAlignment = Enum.HorizontalAlignment.Left,
		Padding = if props.isDirectionalPreferred then UDim.new(0, layoutValues.EntryPadding) else nil,
	})

	if props.showTeamEntry then
		children.TeamEntry = React.createElement(TeamEntryContainer, {
			size = UDim2.new(1, 0, 0, layoutValues.TeamEntrySizeY),
			teamData = props.teamData,
			entrySizeX = props.entrySizeX,
			isSmallTouchDevice = props.isSmallTouchDevice,
			isDirectionalPreferred = props.isDirectionalPreferred,
			layoutOrder = -1,
		})
	end

	if props.teamPlayersCount > 0 then
		local count = 0

		if props.isSmallTouchDevice then
			children.BottomDiv = React.createElement("Frame", {
				Size = UDim2.new(1, 0, 0, 1),
				Position = UDim2.new(0, 0, 0, 0),
				AnchorPoint = Vector2.new(0, 0),
				BackgroundColor3 = Color3.fromRGB(255, 255, 255),
				BackgroundTransparency = 0.8,
				LayoutOrder = props.teamPlayersCount * 2,
			})
		end

		props.teamData.players.iterateData(function(player, key)
			count += 1

			local playerIconInfo
			if FFlagReplacePlayerIconRoduxWithSignal then
				playerIconInfo = playerIconInfoStore.getPlayerIconInfoReactive(player.UserId)(false)
			else
				playerIconInfo = props.playerIconInfos[key]
			end

			local playerRelationship = props.playerRelationships[key]

			if not playerIconInfo or not playerRelationship then
				return
			end

			children["PlayerEntry_" .. tostring(key)] = React.createElement(PlayerEntryContainer, {
				size = UDim2.new(1, layoutValues.EntryXOffset, 0, layoutValues.PlayerEntrySizeY),
				player = player,
				titlePlayerEntry = false,
				entrySizeX = props.entrySizeX,
				playerIconInfo = playerIconInfo,
				playerRelationship = playerRelationship,
				setDropDownPlayerDimensionY = props.setDropDownPlayerDimensionY,
				registerPlayerInstance = props.registerPlayerInstance,
				unregisterPlayerInstance = props.unregisterPlayerInstance,
				setSelectedPlayerId = props.setSelectedPlayerId,
			})

			if props.isSmallTouchDevice then
				children["TopDiv_" .. count] = React.createElement("Frame", {
					Size = UDim2.new(1, 0, 0, 1),
					Position = UDim2.new(0, 0, 0, 0),
					AnchorPoint = Vector2.new(0, 0),
					BackgroundColor3 = Color3.fromRGB(255, 255, 255),
					BackgroundTransparency = 0.8,
					LayoutOrder = (count - 1) * 2,
				})
			end

			if count < props.teamPlayersCount and not props.isSmallTouchDevice and not props.isDirectionalPreferred then
				children["Divider_" .. count] = React.createElement("Frame", {
					Size = UDim2.new(1, 0, 0, 1),
					Position = UDim2.new(0, 0, 1, 0),
					AnchorPoint = Vector2.new(0, 1),
					BackgroundTransparency = style.Theme.Divider.Transparency,
					BackgroundColor3 = style.Theme.Divider.Color,
					BorderSizePixel = 0,
					LayoutOrder = count * 2,
				})
			end
		end, false)
	end

	return React.createElement("Frame", {
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		LayoutOrder = props.layoutOrder,
	}, children)
end

return React.memo(TeamListView)