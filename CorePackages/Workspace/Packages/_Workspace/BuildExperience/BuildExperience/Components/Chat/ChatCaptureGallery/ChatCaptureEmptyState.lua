local BuildExperience = script:FindFirstAncestor("BuildExperience")
local parent = BuildExperience.Parent

local Foundation = require(parent.Foundation)
local React = require(parent.React)

local ChatCaptureToolbarIllustration = require(script.Parent.ChatCaptureToolbarIllustration)
local FFlagBuildExperienceChatCaptureStepRichText = require(BuildExperience.Flags.FFlagBuildExperienceChatCaptureStepRichText)

local Text = Foundation.Text
local View = Foundation.View

local function renderStep(p: number, text: string)
	return React.createElement(View, {
		LayoutOrder = p,
		tag = "row align-y-center gap-small size-full-0 auto-y",
		testId = `ChatCaptureEmptyState.Step.{p}`,
	}, {
		Number = React.createElement(
			View,
			{ LayoutOrder = 1, tag = "row align-x-center align-y-center size-600-600 radius-circle bg-shift-200" },
			{
				Label = React.createElement(Text, {
					Text = tostring(p),
					tag = "auto-xy text-caption-medium content-emphasis",
				}),
			}
		),
		Text = React.createElement(Text, {
			LayoutOrder = 2,
			RichText = if FFlagBuildExperienceChatCaptureStepRichText then true else nil,
			Text = text,
			tag = "fill auto-y text-body-medium text-wrap text-align-x-left content-default",
		}),
	})
end

local function ChatCaptureEmptyState(props)
	local steps = {}
	for k, howToStep in props.howToSteps do
		steps[`Step-{k}`] = renderStep(k, howToStep)
	end

	return React.createElement(
		View,
		{ tag = "col gap-large size-full-0 auto-y padding-bottom-medium", testId = "ChatCaptureEmptyState" },
		{
			Header = React.createElement(
				View,
				{ LayoutOrder = 1, tag = "col align-x-center gap-xsmall size-full-0 auto-y" },
				{
					Title = React.createElement(Text, {
						LayoutOrder = 1,
						Text = props.emptyText,
						tag = "size-full-0 auto-y text-heading-small text-wrap text-align-x-center content-emphasis",
					}),
					Description = React.createElement(Text, {
						LayoutOrder = 2,
						Text = props.descriptionText,
						tag = "size-full-0 auto-y text-body-medium text-wrap text-align-x-center content-muted",
					}),
				}
			),
			Illustration = React.createElement(ChatCaptureToolbarIllustration, {
				LayoutOrder = 2,
				layout = props.toolbarLayout,
			}),
			Steps = React.createElement(
				View,
				{ LayoutOrder = 3, tag = "col gap-medium size-full-0 auto-y" },
				steps
			),
		}
	)
end

return ChatCaptureEmptyState