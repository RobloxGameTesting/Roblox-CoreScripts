local DiscoverabilityModal = script:FindFirstAncestor("DiscoverabilityModal")
local parent = DiscoverabilityModal.Parent
local React = require(parent.React)

local Analytics = DiscoverabilityModal.Analytics
local useAnalytics = require(Analytics.useAnalytics)
local EventNames = require(Analytics.Enums.EventNames)
local Constants = require(DiscoverabilityModal.Common.Constants)

local LegallySensitiveContent = require(parent.LegallySensitiveContent)
local useLegallySensitiveContentAndActions = LegallySensitiveContent.useLegallySensitiveContentAndActions
local ConsentName = LegallySensitiveContent.ConsentName

local useNavigation = require(parent.Navigation).useNavigation
local useDispatch = require(parent.RoactUtils).Hooks.RoactRodux.useDispatch
local SocialModalsCommon = require(parent.SocialModalsCommon)
local UpdateIsDiscoverabilityUnset = SocialModalsCommon.Actions.UpdateIsDiscoverabilityUnset

local Foundation = require(parent.Foundation)
local Dialog = Foundation.Dialog
local DialogSize = Foundation.Enums.DialogSize
local ButtonVariant = Foundation.Enums.ButtonVariant

local function DiscoverabilityWithAudit(_)
	local navigation = useNavigation()
	local dispatch = useDispatch()
	local analytics = useAnalytics()

	local legallySensitiveContentAndActions, v = useLegallySensitiveContentAndActions(
		ConsentName.phoneNumberDiscoverabilityUpsell,
		"generic-lua-discoverability-setting-upsell"
	)
	local wordsOfConsent = legallySensitiveContentAndActions.wordsOfConsent
	local updateSettingWithAuditing = v.updateSettingWithAuditing

	React.useEffect(function()
		analytics.fireAnalyticsEvent(EventNames.DiscoverabilityModalLoad, {
			version = "audit_version",
			wordingVersion = Constants.WORDING_VERSION_1,
		})
	end, {})

	local callback = React.useCallback(function()
		dispatch(UpdateIsDiscoverabilityUnset({ isDiscoverabilityUnset = false }))
	end, {})

	local param = navigation.getParam(Constants.NAVIGATE_ON_ACTIVATED)

	local actions = {
		{
			text = wordsOfConsent.notNow,
			variant = ButtonVariant.Standard,
			onActivated = function()
				analytics.fireAnalyticsEvent(EventNames.DiscoverabilityModalClose, {
					selected = Constants.UNSET,
				})
				callback()
				navigation.pop()
				param()
			end,
		},
		{
			text = wordsOfConsent.turnOn,
			variant = ButtonVariant.Emphasis,
			onActivated = function()
				analytics.fireAnalyticsEvent(EventNames.DiscoverabilityModalContinue, {
					selected = Constants.DISCOVERABLE,
				})
				updateSettingWithAuditing("phoneNumberDiscoverability", "Discoverable")
				callback()
				navigation.pop()
				param()
			end,
		},
	}

	return React.createElement(Dialog.Root, {
		size = DialogSize.Medium,
		hasBackdrop = true,
	}, {
		DialogTitle = React.createElement(Dialog.Title, { text = wordsOfConsent.title }),
		DialogContent = React.createElement(
			Dialog.Content,
			{ LayoutOrder = 2 },
			{
				DialogView = React.createElement(Dialog.Text, { Text = wordsOfConsent.content }),
			}
		),
		DialogActions = React.createElement(Dialog.Actions, {
			LayoutOrder = 3,
			actions = actions,
		}),
	})
end

return DiscoverabilityWithAudit