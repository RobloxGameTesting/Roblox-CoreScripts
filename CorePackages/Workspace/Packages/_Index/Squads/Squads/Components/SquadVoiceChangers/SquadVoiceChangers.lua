local Squads = script:FindFirstAncestor("Squads")
local parent = Squads.Parent

local FFlagSquadsEnableFoundationTestIds = require(Squads.Flags.FFlagSquadsEnableFoundationTestIds)

local Foundation = require(parent.Foundation)

local CrossExperienceVoice = require(parent.CrossExperienceVoice)
local CrossExperienceVoiceManager = CrossExperienceVoice.CrossExperienceVoiceManager

local dependencies = require(Squads.dependencies)

local Cryo = dependencies.Cryo
local React = require(parent.React)
local useParticipant = CrossExperienceVoice.Hooks.useParticipant
local useLocalUserId = require(parent.RobloxAppHooks).useLocalUserId
local useNavigation = dependencies.useNavigation
local BuilderIcons = require(parent.BuilderIcons)

local VoicePackButton = require(script.Parent.VoicePackButton)

local Enums = Foundation.Enums
local IconSize = Enums.IconSize
local InputSize = Enums.InputSize

local v = {
	enableTestingTheme = false,
	closeCentralOverlayThunk = function()
		return { type = "CloseCentralOverlay" }
	end,
}

local function SquadVoiceChangers(p)
	local joined = Cryo.Dictionary.join(v, p)
	local navigation = useNavigation()
	local localUserId = tonumber(useLocalUserId()) or -1
	local participant = useParticipant(localUserId)
	local selectedVoicePack = if participant then participant.selectedVoicePack else nil
	local isVoiceChangerActive = if participant then participant.isVoiceChangerActive else nil
	local isVoiceChangerHearMyselfActive = if participant then participant.isVoiceChangerHearMyselfActive else nil

	local screenProps = navigation.getScreenProps("wideMode", false)

	local text = "bg-surface-0"
	local text2 = "bg-surface-0"

	if joined.enableTestingTheme then
		text = "bg-system-alert"
		text2 = "bg-system-warning"
	end

	local buttons = {}

	local list = {
		{ name = "None" },
		{ name = "Basic" },
		{ name = "Chipmunk" },
		{ name = "Robot" },
		{ name = "HighPitchRobot" },
		{ name = "Monster" },
		{ name = "Dreamy" },
		{ name = "Powerful" },
		{ name = "Ghost" },
	}
	local count = #list + (joined.fillListWithExtraVoicePacks and 25 or 0)

	local function makeButton(key, layoutOrder)
		local item = list[key] or { name = "Voicepack " .. key }
		local name = if joined.fillListWithExtraVoicePacks then item.name or "Voicepack " .. key else item.name

		return React.createElement(VoicePackButton, {
			LayoutOrder = layoutOrder,
			voicePackName = name,
			isVoiceChangerActive = isVoiceChangerActive,
			isSelected = if selectedVoicePack then name == selectedVoicePack else false,
			onActivated = function()
				CrossExperienceVoiceManager.default:setVoicePack(name)
				if name == "None" and isVoiceChangerActive then
					CrossExperienceVoiceManager.default:disableVoiceChanger(localUserId)
				elseif name ~= "None" and not isVoiceChangerActive then
					CrossExperienceVoiceManager.default:enableVoiceChanger(localUserId)
				end
			end,
		})
	end

	for i = 1, count do
		buttons["VoicePackButton_" .. i] = makeButton(i, i)
	end

	local topBar
	if screenProps then
		topBar = React.createElement(
			Foundation.View,
			{ tag = "size-full-0 auto-y", LayoutOrder = 1 },
			{
				Title = React.createElement(Foundation.Text, {
					tag = "position-center-center anchor-center-center text-align-x-center text-align-y-center size-full-0 auto-xy text-heading-small radius-medium "
						.. text2,
					Text = "Choose voice pack",
					LayoutOrder = 1,
					testId = FFlagSquadsEnableFoundationTestIds and "--social-squad-voice-changers--title" or nil,
				}),

				CloseButton = React.createElement(Foundation.View, {
					tag = "position-center-left anchor-center-left auto-xy radius-circle bg-action-subtle padding-xsmall",
					ZIndex = 2,
					onActivated = joined.closeSquadVoiceChangers,
					testId = FFlagSquadsEnableFoundationTestIds and "--social-squad-voice-changers--close-button" or nil,
				}, {
					Icon = React.createElement(Foundation.Icon, {
						tag = "position-center-center anchor-center-center auto-xy",
						name = BuilderIcons.Icon.ArrowLargeLeft,
						size = IconSize.Large,
					}),
				}),

				DoneButton = React.createElement(Foundation.Text, {
					Text = "Done",
					tag = "position-center-right anchor-center-right text-align-x-center text-align-y-center size-2200-0 auto-y text-label-large radius-medium padding-small text-wrap bg-action-subtle",
					LayoutOrder = 2,
					onActivated = joined.closeSquadVoiceChangers,
					testId = FFlagSquadsEnableFoundationTestIds and "--social-squad-voice-changers--done-button" or nil,
				}),
			}
		)
	else
		topBar = React.createElement(
			Foundation.View,
			{ tag = "size-full-0 auto-y", LayoutOrder = 1 },
			{
				Title = React.createElement(Foundation.Text, {
					tag = "position-center-left anchor-center-left text-align-x-left text-align-y-center size-full-0 auto-xy text-heading-small radius-medium "
						.. text2,
					Text = "Choose voice pack",
					LayoutOrder = 1,
					testId = FFlagSquadsEnableFoundationTestIds and "--social-squad-voice-changers--title" or nil,
				}),

				CloseButton = React.createElement(Foundation.View, {
					tag = "position-center-right anchor-center-right auto-xy radius-circle bg-action-subtle padding-xsmall",
					LayoutOrder = 2,
					ZIndex = 2,
					onActivated = joined.closeSquadVoiceChangers,
					testId = FFlagSquadsEnableFoundationTestIds and "--social-squad-voice-changers--close-button" or nil,
				}, {
					Icon = React.createElement(Foundation.Icon, {
						tag = "position-center-center anchor-center-center auto-xy",
						name = BuilderIcons.Icon.X,
						size = IconSize.Large,
					}),
				}),
			}
		)
	end

	return React.createElement(Foundation.View, {
		tag = "size-full-full col align-x-center align-y-top gap-large padding-large radius-medium stroke-emphasis "
			.. text,
		testId = FFlagSquadsEnableFoundationTestIds and "--social-squad-voice-changers" or nil,
	}, {
		TopBar = topBar,
		Divider = React.createElement(Foundation.Divider, {
			variant = Enums.DividerVariant.Default,
			LayoutOrder = 2,
		}),

		HearMyselfBar = React.createElement(Foundation.View, {
			tag = {
				["size-full-0 auto-y row align-x-left align-y-center padding-left-xxlarge padding-right-xxlarge"] = true,
				["bg-system-warning"] = joined.enableTestingTheme,
			},
			LayoutOrder = 3,
		}, {
			HearMyselfLabel = React.createElement(Foundation.Text, {
				Text = "Hear myself",
				tag = "text-align-x-left text-align-y-center size-0-0 auto-xy fill text-label-medium padding-left-large radius-medium text-wrap bg-action-subtle",
				LayoutOrder = 1,
				testId = FFlagSquadsEnableFoundationTestIds and "--social-squad-voice-changers--hear-myself-label"
					or nil,
			}),

			HearMyselfToggleHolder = React.createElement(
				Foundation.View,
				{ tag = "row align-x-center align-y-center size-0-0 auto-xy padding-right-large", LayoutOrder = 2 },
				{
					HearMyselfToggle = React.createElement(Foundation.Toggle, {
						size = InputSize.Medium,
						label = "",
						onActivated = function(_: boolean)
							if isVoiceChangerHearMyselfActive then
								CrossExperienceVoiceManager.default:disableHearMyself(localUserId)
							else
								CrossExperienceVoiceManager.default:enableHearMyself(localUserId)
							end
						end,
						isChecked = isVoiceChangerHearMyselfActive,
						testId = FFlagSquadsEnableFoundationTestIds
							and "--social-squad-voice-changers--hear-myself-toggle"
							or nil,
					}),
				}
			),
		}),

		ButtonsView = React.createElement(Foundation.View, {
			tag = "fill padding-left-medium padding-right-medium padding-bottom-medium radius-medium size-full-full auto-y col align-x-center align-y-top "
				.. text2,
			LayoutOrder = 4,
		}, {
			ButtonsScroller = React.createElement(Foundation.ScrollView, {
				tag = "size-full-0 fill bg-action-subtle",
				scroll = {
					AutomaticCanvasSize = Enum.AutomaticSize.Y,
					CanvasSize = UDim2.new(),
				},
				BorderSizePixel = 0,
			}, {
				Buttons = React.createElement(
					Foundation.View,
					{ tag = "size-full-0 auto-y col align-x-center align-y-top padding-medium fill" },
					buttons
				),
			}),
		}),

		BottomDoneButton = if not screenProps
			then React.createElement(Foundation.Text, {
				Text = "Done",
				tag = "position-center-center anchor-center-center text-align-x-center text-align-y-center size-full-0 auto-y text-label-large radius-medium padding-small text-wrap bg-action-subtle",
				LayoutOrder = 5,
				onActivated = joined.closeSquadVoiceChangers,
				testId = FFlagSquadsEnableFoundationTestIds and "--social-squad-voice-changers--done-button" or nil,
			})
			else nil,
	})
end

return SquadVoiceChangers