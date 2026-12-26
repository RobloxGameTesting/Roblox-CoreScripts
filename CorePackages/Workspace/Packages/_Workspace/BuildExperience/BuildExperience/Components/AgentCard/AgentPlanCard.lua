local BuildExperience = script:FindFirstAncestor("BuildExperience")
local parent = BuildExperience.Parent

local Foundation = require(parent.Foundation)
local Markdown = require(parent.Markdown)
local React = require(parent.React)
local useLocalization = require(parent.Localization).Hooks.useLocalization
local LocalizationStrings = require(BuildExperience.LocalizationStrings)

local AgentCard = require(script.Parent.AgentCard)
local AgentCardActions = require(script.Parent.AgentCardActions)
local getMarkdownRendererProps = require(BuildExperience.utils.getMarkdownRendererProps)

local FFlagBuildExperienceMarkdownCommonMarkProfile = require(BuildExperience.Flags.FFlagBuildExperienceMarkdownCommonMarkProfile)
local ChatCardPriority = require(BuildExperience.Components.Chat.ChatCardEmphasis.ChatCardPriority)
local useChatCardEmphasis = require(BuildExperience.Components.Chat.ChatCardEmphasis.useChatCardEmphasis)

local Button = Foundation.Button
local Sheet = Foundation.Sheet
local Text = Foundation.Text
local View = Foundation.View

local ButtonVariant = Foundation.Enums.ButtonVariant
local FillBehavior = Foundation.Enums.FillBehavior
local InputSize = Foundation.Enums.InputSize

local MarkdownViewer = Markdown.Components.MarkdownViewer

local function AgentPlanSheet(props)
	local localization = useLocalization({ overview = LocalizationStrings.AGENT_PLAN_OVERVIEW })
	local tokens = Foundation.Hooks.useTokens()
	local default = tokens.Color.Content.Default
	local markdownRendererProps = React.useMemo(function()
		return getMarkdownRendererProps(tokens, default)
	end, { tokens, default })

	return React.createElement(Sheet.Root, {
		isOpen = props.isOpen,
		onClose = props.onClose,
		snapPoints = { 0.5, 1 },
		defaultSnapPointIndex = 1,
		testId = props.testId,
	}, {
		Header = React.createElement(Sheet.Header, nil, {
			Title = React.createElement(Text, {
				LayoutOrder = 1,
				Text = props.title,
				tag = "size-full-0 auto-y margin-x-small padding-y-small text-heading-small text-wrap text-align-x-left content-emphasis",
			}),
		}),
		Content = React.createElement(Sheet.Content, nil, {
			OverviewAndBody = React.createElement(
				View,
				{ tag = "col gap-xsmall size-full-0 auto-y margin-x-small padding-bottom-large" },
				{
					Overview = React.createElement(Text, {
						LayoutOrder = 1,
						Text = localization.overview,
						tag = "size-full-0 auto-y text-title-medium text-wrap text-align-x-left content-default",
					}),
					Body = React.createElement(MarkdownViewer, {
						Markdown = props.textContent,
						WrapperProps = {
							LayoutOrder = 2,
							tag = "size-full-0 auto-y text-body-medium content-emphasis",
							testId = `{props.testId}-text-content`,
						},
						MarkdownRendererProps = markdownRendererProps,
						ParserProfile = FFlagBuildExperienceMarkdownCommonMarkProfile and "CommonMark" or nil,
					}),
				}
			),
		}),
	})
end

local function AgentPlanCard(props)
	local localization = useLocalization({
		build = LocalizationStrings.AGENT_PLAN_BUILD,
		view = LocalizationStrings.AGENT_PLAN_VIEW,
	})
	local testId = props.testId or "agent-plan-card"
	local isOpen, setIsOpen = React.useState(false)

	local chatCardEmphasis = useChatCardEmphasis(if props.isBuildDisabled ~= true then ChatCardPriority.AgentProposal else nil)

	local onActivated = React.useCallback(function()
		if props.isBuildDisabled == true then
			return
		end
		props.onBuild()
	end, { props.isBuildDisabled, props.onBuild })

	local onActivated2 = React.useCallback(function()
		setIsOpen(true)
	end, {})

	local onClose = React.useCallback(function()
		setIsOpen(false)
	end, {})

	return React.createElement(React.Fragment, nil, {
		Card = React.createElement(AgentCard, {
			title = props.title,
			textContent = props.summary or props.textContent,
			layoutOrder = props.layoutOrder,
			testId = testId,
		}, {
			Actions = React.createElement(AgentCardActions, nil, {
				Build = React.createElement(Button, {
					LayoutOrder = 1,
					text = localization.build,
					size = InputSize.Small,
					variant = if chatCardEmphasis == false then ButtonVariant.SoftEmphasis else ButtonVariant.Emphasis,
					fillBehavior = FillBehavior.Fill,
					isDisabled = props.isBuildDisabled == true,
					onActivated = onActivated,
					testId = `{testId}-build-button`,
				}),
				View = React.createElement(Button, {
					LayoutOrder = 2,
					text = localization.view,
					size = InputSize.Small,
					variant = ButtonVariant.Standard,
					fillBehavior = FillBehavior.Fill,
					onActivated = onActivated2,
					testId = `{testId}-view-button`,
				}),
			}),
		}),
		Sheet = React.createElement(AgentPlanSheet, {
			title = props.title,
			textContent = props.textContent,
			isOpen = isOpen,
			onClose = onClose,
			testId = `{testId}-sheet`,
		}),
	})
end

return AgentPlanCard