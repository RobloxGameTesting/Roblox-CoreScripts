local HttpService = game:GetService("HttpService")

local Squads = script:FindFirstAncestor("Squads")
local parent = Squads.Parent

local FFlagSquadsEnableFoundationTestIds = require(Squads.Flags.FFlagSquadsEnableFoundationTestIds)

local dependencies = require(Squads.dependencies)
local React = dependencies.React
local Foundation = dependencies.Foundation
local useEffectOnce = dependencies.Hooks.useEffectOnce
local useLocalization = dependencies.Hooks.useLocalization

local Icon = Foundation.Icon
local Text = Foundation.Text
local View = Foundation.View
local IconSize = Foundation.Enums.IconSize
local useTokens = Foundation.Hooks.useTokens

local useLocalUserId = require(parent.RobloxAppHooks).useLocalUserId

local SquadExternalContractContext = require(parent.SquadsCore.SquadExternalContractProvider).SquadExternalContractContext
local useCurrentSquadMembers = require(parent.SquadsCore.Hooks).useCurrentSquadMembers
local EventNames = require(parent.SquadsCore.EventNames)

local SquadLobbyLuckyRecommendationModal = require(script.Parent.SquadLobbyLuckyRecommendationModal)

local function SquadLobbyLuckyRecommendationRow(_)
	local tokens = useTokens()
	local state, setState = React.useState(false)
	local localization = useLocalization({
		title = "Feature.Squads.Label.LuckyRecommendationRow",
		body = "Feature.Squads.Description.LuckyRecommendationRow",
	})

	local localUserId = tonumber(useLocalUserId()) or 0
	local squadExternalContract = React.useContext(SquadExternalContractContext)
	local current = useCurrentSquadMembers()
	local ref = React.useRef(current)
	ref.current = current

	local ref2 = React.useRef("")

	useEffectOnce(function()
		squadExternalContract.fireSquadAnalytics(EventNames.LuckyRecommendationRowImpression, {
			localUserId = localUserId,
			clientTimestamp = os.time(),
		})
	end, true)

	local onActivated = React.useCallback(function()
		local guid = HttpService:GenerateGUID(false)
		ref2.current = guid
		local current = ref.current
		squadExternalContract.fireSquadAnalytics(EventNames.LuckyRecommendationInvoked, {
			luckyRecommendationSessionId = guid,
			localUserId = localUserId,
			squadMemberCount = if current then #current else 0,
			clientTimestamp = os.time(),
		})
		setState(true)
	end, { localUserId, squadExternalContract })

	local onClose = React.useCallback(function()
		setState(false)
	end, {})

	return React.createElement(React.Fragment, nil, {
		Row = React.createElement(
			View,
			{ tag = "size-full-0 auto-y padding-x-xlarge" },
			{
				Card = React.createElement(View, {
					tag = "row align-y-center gap-medium size-full-0 auto-y stroke-standard stroke-position-inner stroke-default radius-medium bg-surface-0 gui-object-defaults",
					padding = {
						left = UDim.new(0, tokens.Padding.XLarge),
						right = UDim.new(0, tokens.Padding.Medium),
						top = UDim.new(0, tokens.Padding.Large),
						bottom = UDim.new(0, tokens.Padding.Large),
					},
					onActivated = onActivated,
					testId = FFlagSquadsEnableFoundationTestIds and "--social-squad-lobby-lucky-recommendation-row"
						or nil,
				}, {
					Content = React.createElement(
						View,
						{ tag = "col fill gap-xsmall auto-y", LayoutOrder = 1 },
						{
							Title = React.createElement(Text, {
								tag = "size-full-0 auto-y text-title-medium text-no-wrap text-align-x-left text-truncate-end content-emphasis",
								LayoutOrder = 1,
								Text = localization.title,
								testId = FFlagSquadsEnableFoundationTestIds
									and "--social-squad-lobby-lucky-recommendation-row--title"
									or nil,
							}),
							Body = React.createElement(Text, {
								tag = "size-full-0 auto-y text-body-medium text-no-wrap text-align-x-left text-truncate-end content-default",
								LayoutOrder = 2,
								Text = localization.body,
								testId = FFlagSquadsEnableFoundationTestIds
									and "--social-squad-lobby-lucky-recommendation-row--body"
									or nil,
							}),
						}
					),

					Chevron = React.createElement(Icon, {
						LayoutOrder = 2,
						name = "chevron-large-right",
						size = IconSize.Small,
					}),
				}),
			}
		),

		Modal = if state
			then React.createElement(SquadLobbyLuckyRecommendationModal, {
				onClose = onClose,
				sessionId = ref2.current,
			})
			else nil,
	})
end

return SquadLobbyLuckyRecommendationRow