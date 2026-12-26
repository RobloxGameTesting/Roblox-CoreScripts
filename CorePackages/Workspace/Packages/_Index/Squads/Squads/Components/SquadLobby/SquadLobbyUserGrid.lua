local Squads = script:FindFirstAncestor("Squads")
local dependencies = require(Squads.dependencies)

local parent = Squads.Parent
local React = require(parent.React)
local useLocalUserId = require(parent.RobloxAppHooks).useLocalUserId

local Cryo = dependencies.Cryo
local Foundation = dependencies.Foundation
local Roact = dependencies.Roact
local useSelector = dependencies.Hooks.useSelector
local SquadState = require(parent.SquadsCore.Enums).SquadState
local useSquadState = require(parent.SquadsCore.Hooks).useSquadState

local useTokens = Foundation.Hooks.useTokens

local ModelTypes = require(Squads.Common.ModelTypes)
local SquadUserPartyStatus = require(Squads.Enums.SquadUserPartyStatus)

local SquadLobbyUserCard = require(script.Parent.SquadLobbyUserCard)
local SquadLobbyUpsellCard = require(script.Parent.SquadLobbyUpsellCard)

local SharedFlags = require(parent.SharedFlags)

local FFlagEnableSquadRegroupExperimentationSmallScreenFix = SharedFlags.FFlagEnableSquadRegroupExperimentationSmallScreenFix

local function SquadLobbyUserGrid(props)
	local tokens = useTokens()
	local localUserId = tonumber(useLocalUserId()) or 0
	local squadState = useSquadState()

	local medium = tokens.Gap.Medium
	local xLarge = tokens.Padding.XLarge
	local vector, count, count2 = React.useMemo(function()
		if props.containerSize.Y == 0 or props.containerSize.X == 0 then
			return Vector2.new(0, 0), 0, 0
		end

		local x = props.containerSize.X - xLarge * 2
		local ratio = x / props.containerSize.Y

		local len = if squadState ~= SquadState.Active
			then 1
			else math.max(#Cryo.List.filter(props.users, function(user)
				return user.partyStatus ~= SquadUserPartyStatus.Inactive
			end), 2)

		local flag = len <= 3 and ratio > 1.75 and x >= len * 120 + (len - 1) * medium
		local v, v2

		if flag then
			v = 1
			v2 = len
		elseif len <= 3 then
			v = len
			v2 = 1
		else
			v = math.ceil(len / 2)
			v2 = 2
		end

		local clamped = math.clamp(math.floor((props.containerSize.Y + medium) / (120 + medium)), 1, 3)
		local min = math.min(v, clamped)

		local x2 = (x + medium) / v2 - medium

		local y
		if FFlagEnableSquadRegroupExperimentationSmallScreenFix then
			y = math.max(120, props.containerSize.Y + medium) / min - medium
		else
			y = (props.containerSize.Y + medium) / min - medium
		end
		return Vector2.new(x2, y), v, v2
	end, { medium, props.containerSize, props.users, xLarge })

	local callback = React.useCallback(function(p)
		return p.Squad.UserBlocking.isBlockedByMe
	end, {})

	local result = useSelector(callback)

	local result2 = React.useMemo(function()
		if vector.X == 0 or vector.Y == 0 then
			return {}
		end

		local list = {}

		local function fn(layoutOrder, user, isConnecting)
			return React.createElement(SquadLobbyUserCard, {
				size = UDim2.fromOffset(vector.X, vector.Y),
				isBlocked = result[tostring(user.userId)],
				isConnecting = isConnecting,
				layoutOrder = layoutOrder,
				onActivated = props.onUserCardActivated,
				user = user,
				isInExperience = props.isInExperience,
				openSquadVoiceAbuseReport = props.openSquadVoiceAbuseReport,
			})
		end

		for i, user in ipairs(props.users) do
			if user.partyStatus ~= SquadUserPartyStatus.Inactive then
				if user.userId == localUserId then
					table.insert(list, fn(0, user, user.partyStatus == SquadUserPartyStatus.Connecting))
				else
					table.insert(list, fn(i, user, user.partyStatus == SquadUserPartyStatus.Connecting))
				end
			end
		end
		if #list == 1 and squadState ~= SquadState.Initializing then
			local element = React.createElement(SquadLobbyUpsellCard, {
				size = UDim2.fromOffset(vector.X, vector.Y),
				layoutOrder = #list + 1,
				navigateToHomePage = props.navigateToHomePage,
				navigateToSquadInviteFriends = props.navigateToSquadInviteFriends,
			})
			table.insert(list, element)
		end

		local children = {}
		for i = 1, count do
			local children2 = {}

			for j = 1, count2 do
				local sum = (i - 1) * count2 + j
				if list[sum] then
					children2["Card" .. sum] = list[sum]
				end
			end

			children2.UIListLayout = React.createElement("UIListLayout", {
				FillDirection = Enum.FillDirection.Horizontal,
				HorizontalAlignment = Enum.HorizontalAlignment.Center,
				SortOrder = Enum.SortOrder.LayoutOrder,
				Padding = UDim.new(0, medium),
			})

			children["Row" .. i] = React.createElement("Frame", {
				Size = UDim2.new(1, 0, 0, vector.Y),
				BackgroundTransparency = 1,
				LayoutOrder = i,
			}, children2)
		end

		return children
	end, {
		vector,
		medium,
		result,
		localUserId,
		count2,
		count,
		props.navigateToHomePage,
		props.navigateToSquadInviteFriends,
		props.onUserCardActivated,
		props.openSquadVoiceAbuseReport,
		props.users,
		squadState,
	})

	result2.UIListLayout = React.createElement("UIListLayout", {
		FillDirection = Enum.FillDirection.Vertical,
		HorizontalAlignment = Enum.HorizontalAlignment.Center,
		VerticalAlignment = Enum.VerticalAlignment.Top,
		SortOrder = Enum.SortOrder.LayoutOrder,
		Padding = UDim.new(0, medium),
	})

	result2.UIPadding = React.createElement("UIPadding", {
		PaddingBottom = props.paddingBottom,
		PaddingLeft = UDim.new(0, xLarge),
		PaddingRight = UDim.new(0, xLarge),
	})

	return Roact.createFragment(result2)
end

return SquadLobbyUserGrid