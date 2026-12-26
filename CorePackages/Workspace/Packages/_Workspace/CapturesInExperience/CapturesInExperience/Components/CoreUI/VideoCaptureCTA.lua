local Package = script.Parent.Parent.Parent
local parent = Package.Parent

local CoreGui = game:GetService("CoreGui")

local Localization = require(parent.Localization)
local React = require(parent.React)
local UIBlox = require(parent.UIBlox)
local Foundation = require(parent.Foundation)
local normalizeFontFace = Foundation.Utility.normalizeFontFace

local useAnalytics = require(Package.Analytics.useAnalytics)
local useLocalization = Localization.Hooks.useLocalization
local useStyle = UIBlox.Core.Style.useStyle

local Button = UIBlox.App.Button.Button
local ButtonType = UIBlox.App.Button.Enum.ButtonType
local EventNames = require(Package.Analytics.EventNames)

local function VideoCaptureCTA(p)
	local analytics = useAnalytics()
	local style = useStyle()

	local localization = useLocalization({
		videoCTATitle = "Feature.Captures.Title.VideoCTA",
		videoEducationalText = "Feature.Captures.Label.VideoEducationalText",
		startRecording = "Feature.Captures.Control.StartRecordingVideo",
		stopRecording = "Feature.Captures.Control.StopRecordingVideo",
	})

	local state, setState = React.useState(false)

	React.useEffect(function()
		local videoRecordingChangeRequestConnection
		local gameOptions = settings():FindFirstChild("Game Options")
		if gameOptions then
			videoRecordingChangeRequestConnection = gameOptions.VideoRecordingChangeRequest:connect(function(p)
				setState(p)
			end)
		end

		return function()
			if videoRecordingChangeRequestConnection then
				videoRecordingChangeRequestConnection:disconnect()
			end
		end
	end, { analytics.fireEvent })

	local onActivated = React.useCallback(function()
		if state then
			analytics.fireEvent(EventNames.CapturesMigratedLegacyVideoRecordDeactivated)
		else
			p.closeSettingsMenu()
			analytics.fireEvent(EventNames.CapturesMigratedLegacyVideoRecordActivated)
		end

		CoreGui:ToggleRecording()
	end, { analytics.fireEvent, state, p.closeSettingsMenu })

	local color = style.Theme.BackgroundDefault.Color
	local transparency = style.Theme.BackgroundDefault.Transparency

	local textDefaultColor = style.Theme.TextDefault.Color
	local textSize = style.Font.BaseSize * style.Font.CaptionBody.RelativeSize

	local textEmphasisColor = style.Theme.TextEmphasis.Color
	local textSize2 = style.Font.BaseSize * style.Font.Header2.RelativeSize

	return React.createElement("Frame", {
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundColor3 = color,
		BackgroundTransparency = transparency,
		BorderSizePixel = 0,
		LayoutOrder = 3,
		Size = UDim2.fromScale(1, 0),
	}, {
		TextFrame = React.createElement("Frame", {
			AutomaticSize = Enum.AutomaticSize.Y,
			BackgroundTransparency = 1,
			Size = UDim2.fromScale(0.7, 0),
		}, {
			Layout = React.createElement("UIListLayout", {
				FillDirection = Enum.FillDirection.Vertical,
				HorizontalAlignment = Enum.HorizontalAlignment.Center,
				SortOrder = Enum.SortOrder.LayoutOrder,
				VerticalAlignment = Enum.VerticalAlignment.Top,
			}),

			Title = React.createElement("TextLabel", {
				BackgroundTransparency = 1,
				FontFace = normalizeFontFace(style.Tokens.Typography.TitleLarge.Font),
				LayoutOrder = 1,
				Size = UDim2.new(1, 0, 0, 30),
				Text = localization.videoCTATitle,
				TextColor3 = textEmphasisColor,
				TextSize = textSize2,
				TextXAlignment = Enum.TextXAlignment.Left,
			}),

			EducationalLabel = React.createElement("TextLabel", {
				BackgroundTransparency = 1,
				FontFace = normalizeFontFace(style.Tokens.Typography.BodySmall.Font),
				LayoutOrder = 2,
				Size = UDim2.new(1, 0, 0, 40),
				Text = localization.videoEducationalText,
				TextColor3 = textDefaultColor,
				TextSize = textSize,
				TextWrapped = true,
				TextXAlignment = Enum.TextXAlignment.Left,
			}),
		}),

		CapturesToggleFrame = React.createElement("Frame", {
			AnchorPoint = Vector2.new(1, 0.5),
			BackgroundTransparency = 1,
			Position = UDim2.fromScale(1, 0.5),
			Size = UDim2.fromOffset(224, 44),
		}, {
			RecordButton = React.createElement(Button, {
				buttonType = ButtonType.Secondary,
				onActivated = onActivated,
				size = UDim2.fromScale(1, 1),
				text = if state then localization.stopRecording else localization.startRecording,
			}),
		}),
	})
end

return VideoCaptureCTA