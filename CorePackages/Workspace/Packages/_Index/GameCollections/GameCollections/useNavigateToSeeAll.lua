local GameCollections = script:FindFirstAncestor("GameCollections")
local parent = GameCollections.Parent
local React = require(parent.React)
local useDispatch = require(parent.RoactUtils).Hooks.RoactRodux.useDispatch
local RobloxAppEnums = require(parent.RobloxAppEnums)
local AppPage = RobloxAppEnums.AppPage
local navigateDown = require(parent.NavigationRodux).Thunks.NavigateDown
local DiscoveryTypes = require(parent.DiscoveryTypes)
local SharedFlags = require(parent.SharedFlags)
local FFlagSignalsNavP3Dispatch = SharedFlags.FFlagSignalsNavP3Dispatch

local navigationCommands =
	if FFlagSignalsNavP3Dispatch then require(parent.RobloxAppNavigation).NavigationCommands else nil

local function useNavigateToSeeAll(
	p,
	isOmni: boolean,
	p2: number?,
	sortPageId: string?,
	p3: string?,
	pageContext: string?
)
	local dispatch = useDispatch()

	local callback = React.useCallback(
		function()
			if p == nil then
				return
			end

			local v = {
				name = AppPage.GamesList,
				detail = p3,
				extraProps = {
					sortPageId = sortPageId,
					sortName = p3,
					pageContext = pageContext,
					isOmni = isOmni,
					sortIndex = if isOmni then p2 else nil,
				},
			}
			if FFlagSignalsNavP3Dispatch then
				navigationCommands.down(navigationCommands.fromLegacyPage(v))
			else
				dispatch(navigateDown(v))
			end
		end,
		{
			dispatch,
			isOmni,
			p,
			p2,
			p3,
			pageContext,
			sortPageId,
		}
	)

	return callback
end

return useNavigateToSeeAll