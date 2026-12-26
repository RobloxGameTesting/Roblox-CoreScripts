local CorePackages = game:GetService("CorePackages")
local Roact = require(CorePackages.Packages.Roact)
local RoactRodux = require(CorePackages.Packages.RoactRodux)
local UIBlox = require(CorePackages.Packages.UIBlox)
local Foundation = require(CorePackages.Packages.Foundation)
local ColorMode = Foundation.Enums.ColorMode
local t = require(CorePackages.Packages.t)

local Package = script.Parent.Parent

local withStyle = UIBlox.Core.Style.withStyle
local AppStyleProvider = UIBlox.App.Style.AppStyleProvider
local Dark = ColorMode.Dark

local SetFeedbackFlowState = require(Package.Actions.SetFeedbackFlowState)
local SetScreenSize = require(Package.Actions.SetScreenSize)

local withLocalization = require(CorePackages.Workspace.Packages.Localization).withLocalization

local Assets = require(Package.Resources.Assets)

local FeedbackReportDialog = require(Package.Components.FeedbackReportDialog)
local RefinedFeedbackBar = require(Package.Components.RefinedFeedbackBar)
local FeedbackSubmissionToast = require(Package.Components.FeedbackSubmissionToast)
local HelpModal = require(Package.Components.HelpModal)
local OnboardingModal = require(Package.Components.OnboardingModal)

local SharedFlags = require(CorePackages.Workspace.Packages.SharedFlags)
local FFlagInExperienceUseAppStyleProvider = SharedFlags.FFlagInExperienceUseAppStyleProvider

local FeedbackApp = Roact.PureComponent:extend("FeedbackApp")

FeedbackApp.validateProps = t.strictInterface({ setScreenGuiSize = t.callback })

function FeedbackApp:render()
	return Roact.createElement(
		if FFlagInExperienceUseAppStyleProvider then AppStyleProvider else UIBlox.Core.Style.Provider,
		if FFlagInExperienceUseAppStyleProvider then {
			style = { themeName = Dark },
		} else {},
		{
			Gui = Roact.createElement("ScreenGui", {
				AutoLocalize = false,
				IgnoreGuiInset = true,
				OnTopOfCoreBlur = true,
				ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
				[Roact.Change.AbsoluteSize] = self.props.setScreenGuiSize,
			}, {
				ScreenFrame = Roact.createElement("Frame", {
					BackgroundTransparency = 1,
					Size = UDim2.new(1, 0, 1, 0),
					ZIndex = 10,
				}, {
					FeedbackSubmissionToast = Roact.createElement(FeedbackSubmissionToast),
					HelpModal = Roact.createElement(HelpModal),
					OnboardingModal = Roact.createElement(OnboardingModal),
					FeedbackReportDialog = Roact.createElement(FeedbackReportDialog),
				}),
				RefinedFeedbackBar = withLocalization({
					feedbackBarText = "CoreScripts.Feedback.FeedbackBar.MainLabel",
				})(function(p)
					return withStyle(function(p2)
						local font = p2.Font
						return Roact.createElement(RefinedFeedbackBar, {
							leftHint = {
								text = p.feedbackBarText,
								hintTextSize = font.BaseSize * font.Body.RelativeSize,
								maxWidth = 200,
								icon = Assets.Images.FeedbackBarHintIcon,
							},
						}, {})
					end)
				end),
			}),
		}
	)
end

return RoactRodux.connect(function() end, function(callback)
	return {
		setScreenGuiSize = function(guiObject)
			callback(SetScreenSize(guiObject.AbsoluteSize))
		end,
		setFeedbackFlowState = function(feedbackFlowState)
			callback(function(object)
				object:dispatch(SetFeedbackFlowState(feedbackFlowState))
			end)
		end,
	}
end)(FeedbackApp)