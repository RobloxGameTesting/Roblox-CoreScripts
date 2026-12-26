local BuildExperience = script:FindFirstAncestor("BuildExperience")
local parent = BuildExperience.Parent

local Foundation = require(parent.Foundation)
local Markdown = require(parent.Markdown)
local React = require(parent.React)

local ChatScrollAnchorContext = require(BuildExperience.Chat.ChatScrollAnchorContext)
local FFlagBuildExperienceStepTextAnimation = require(BuildExperience.Flags.FFlagBuildExperienceStepTextAnimation)
local FFlagBuildExperienceTurnWorkTelemetry = require(BuildExperience.Flags.FFlagBuildExperienceTurnWorkTelemetry)
local TurnWorkTelemetryContext = require(BuildExperience.Chat.TurnWorkTelemetryContext)

local FFlagBuildExperienceChatAccordionScrollAnchor = require(BuildExperience.Flags.FFlagBuildExperienceChatAccordionScrollAnchor)
local HeightReveal = if FFlagBuildExperienceStepTextAnimation then require(script.Parent.HeightReveal) else nil
local escapeRichText = require(BuildExperience.utils.escapeRichText)
local getMarkdownRendererProps = require(BuildExperience.utils.getMarkdownRendererProps)
local chatTypes = require(BuildExperience.Chat.chatTypes)

local MarkdownViewer = Markdown.Components.MarkdownViewer

local Icon = Foundation.Icon
local Progress = Foundation.Progress
local Text = Foundation.Text
local View = Foundation.View

local IconName = Foundation.Enums.IconName
local IconSize = Foundation.Enums.IconSize
local ProgressShape = Foundation.Enums.ProgressShape
local ProgressSize = Foundation.Enums.ProgressSize
local StateLayerAffordance = Foundation.Enums.StateLayerAffordance

local function colorToHex(muted): string -- 1 equivalent call inferred from this helper
	return `#{muted.Color3:ToHex()}`
end

local function getBodyText(body: string?, answers): string?
	if answers == nil or #answers == 0 then
		return body
	end
	local texts = {}
	if body ~= nil then
		table.insert(texts, escapeRichText(body))
	end
	for _, answer in answers do
		local texts2 = { `<b>{escapeRichText(answer.question)}</b>` }
		for _, answer2 in answer.answers do
			table.insert(texts2, `<font transparency="0.3">{escapeRichText(answer2)}</font>`)
		end
		table.insert(texts, table.concat(texts2, "\n"))
	end
	return table.concat(texts, "\n\n")
end

local function StepActivityRow(props)
	local tokens = Foundation.Hooks.useTokens()
	local groupTransparency = React.useBinding(0)
	local size_500 = tokens.Size.Size_500
	local body = props.body
	local answers = props.answers
	local richText = answers ~= nil and #answers > 0
	local bodyText = getBodyText(body, answers)
	local markdown = props.markdown
	local flag = bodyText ~= nil or markdown ~= nil
	local markdownRendererProps = React.useMemo(function()
		return getMarkdownRendererProps(tokens, tokens.Color.Content.Muted)
	end, { tokens })
	local isExpanded = props.isExpanded == true
	local onToggle = props.onToggle

	local ref = if FFlagBuildExperienceChatAccordionScrollAnchor then React.useRef(nil) else nil

	local chatScrollAnchor =
		if FFlagBuildExperienceChatAccordionScrollAnchor then React.useContext(ChatScrollAnchorContext) else nil

	local turnWorkTelemetry =
		if FFlagBuildExperienceTurnWorkTelemetry then React.useContext(TurnWorkTelemetryContext) else nil
	local current = props.index
	if FFlagBuildExperienceTurnWorkTelemetry then
		local v = isExpanded and flag
		local ref2 = React.useRef(current)
		ref2.current = current
		React.useEffect(function()
			if turnWorkTelemetry == nil or not v then
				return nil
			end
			local current = ref2.current
			local stepSpan = turnWorkTelemetry.openStepSpan(current)
			return function()
				turnWorkTelemetry.closeStepSpan(stepSpan)
			end
		end, { turnWorkTelemetry, v })
	end
	local onActivated = React.useCallback(
		function()
			if FFlagBuildExperienceChatAccordionScrollAnchor and chatScrollAnchor ~= nil and ref ~= nil then
				chatScrollAnchor(ref.current)
			end
			if turnWorkTelemetry ~= nil then
				turnWorkTelemetry.recordStepToggle(current, not isExpanded)
			end
			if onToggle ~= nil then
				onToggle()
			end
		end,
		if FFlagBuildExperienceTurnWorkTelemetry then {
			chatScrollAnchor,
			onToggle,
			turnWorkTelemetry,
			current,
			isExpanded,
		} else { chatScrollAnchor, onToggle }
	)

	local match, match2 = string.match(props.title, "^(%S+)%s+(.*)$")
	local text = `<b>{escapeRichText(match or props.title)}</b>`
	if match2 ~= nil and match2 ~= "" then
		text ..= ` <font color="{colorToHex(tokens.Color.Content.Muted)}">{escapeRichText(match2)}</font>` -- inferred equivalent call
	end

	local body2
	if FFlagBuildExperienceStepTextAnimation or isExpanded and (bodyText ~= nil or markdown ~= nil) then
		body2 = React.createElement(
			View,
			{ LayoutOrder = 2, tag = "row gap-small size-full-0 auto-y padding-y-xxsmall" },
			{
				Gutter = React.createElement(View, {
					LayoutOrder = 1,
					Size = UDim2.fromOffset(size_500, 0),
					tag = "self-stretch",
				}, {
					Rail = if props.isLast ~= true or richText
						then React.createElement(View, {
							AnchorPoint = Vector2.new(0.5, 0),
							Position = UDim2.fromScale(0.5, 0),
							Size = UDim2.new(0, 1, 1, 0),
							testId = "StepActivityRow.Rail",
							tag = "bg-shift-400",
						})
						else nil,
				}),

				Content = React.createElement(
					View,
					{ LayoutOrder = 2, tag = "col gap-small fill auto-y" },
					{
						Text = if bodyText ~= nil
							then React.createElement(Text, {
								LayoutOrder = 1,
								RichText = richText,
								Text = bodyText,
								testId = "StepActivityRow.Body",
								tag = "size-full-0 auto-y text-body-small text-wrap text-align-x-left content-muted",
							})
							else nil,

						Markdown = if markdown ~= nil
							then React.createElement(MarkdownViewer, {
								Markdown = markdown,
								WrapperProps = {
									LayoutOrder = 2,
									tag = "col size-full-0 auto-y text-body-small content-muted",
									testId = "StepActivityRow.Markdown",
								},
								MarkdownRendererProps = markdownRendererProps,
							})
							else nil,
					}
				),
			}
		)
	end

	return React.createElement(View, {
		LayoutOrder = props.LayoutOrder,
		tag = "col size-full-0 auto-y",
	}, {
		Step = React.createElement(View, {
			LayoutOrder = 1,
			ref = ref,
			onActivated = if flag then onActivated else nil,
			stateLayer = { affordance = StateLayerAffordance.None },
			tag = "row align-y-top gap-small size-full-0 auto-y",
			testId = "StepActivityRow.Summary",
		}, {
			Marker = React.createElement(View, {
				LayoutOrder = 1,
				Size = UDim2.fromOffset(size_500, size_500),
				tag = "align-x-center align-y-center",
			}, {
				Check = if props.isRunning ~= true and props.isFailed ~= true
					then React.createElement(Icon, {
						name = IconName.Check,
						size = IconSize.Medium,
						style = tokens.Color.Content.Default,
						testId = "StepActivityRow.Check",
					})
					else nil,

				Failed = if props.isRunning ~= true and props.isFailed == true
					then React.createElement(Icon, {
						name = IconName.X,
						size = IconSize.Medium,
						style = tokens.Color.Content.Default,
						testId = "StepActivityRow.Failed",
					})
					else nil,

				Spinner = if props.isRunning == true
					then React.createElement(View, {
						GroupTransparency = groupTransparency,
						tag = "auto-xy clip",
					}, {
						Progress = React.createElement(Progress, {
							shape = ProgressShape.Circle,
							size = ProgressSize.Small,
							testId = "StepActivityRow.Spinner",
						}),
					})
					else nil,
			}),

			Title = React.createElement(Text, {
				LayoutOrder = 2,
				RichText = true,
				Text = text,
				testId = "StepActivityRow.Title",
				tag = "fill auto-y text-body-medium text-wrap text-align-x-left content-emphasis",
			}),

			Chevron = if flag
				then React.createElement(View, {
					LayoutOrder = 3,
					Size = UDim2.fromOffset(tokens.Size.Size_300, size_500),
				}, {
					Icon = React.createElement(Icon, {
						AnchorPoint = Vector2.new(0.5, 0.5),
						Position = UDim2.fromScale(0.5, 0.5),
						name = if isExpanded then IconName.ChevronSmallUp else IconName.ChevronSmallDown,
						size = IconSize.XSmall,
						style = tokens.Color.Content.Muted,
						testId = "StepActivityRow.Chevron",
					}),
					HitArea = React.createElement(View, {
						AnchorPoint = Vector2.new(0.5, 0.5),
						Position = UDim2.fromScale(0.5, 0.5),
						Size = UDim2.fromOffset(tokens.Size.Size_1000, tokens.Size.Size_800),
						onActivated = onActivated,
						selection = { Selectable = false },
						stateLayer = { affordance = StateLayerAffordance.None },
						testId = "StepActivityRow.ChevronHitArea",
					}),
				})
				else nil,
		}),

		Body = if FFlagBuildExperienceStepTextAnimation
			then React.createElement(HeightReveal, {
				LayoutOrder = 2,
				isOpen = isExpanded and flag,
			}, { Body = body2 })
			else body2,

		Connector = if props.isLast ~= true
			then React.createElement(View, {
				LayoutOrder = 3,
				Size = UDim2.fromOffset(size_500, tokens.Size.Size_250),
				tag = "align-x-center align-y-center",
			}, {
				Line = React.createElement(View, {
					Size = UDim2.fromOffset(1, tokens.Size.Size_150),
					testId = "StepActivityRow.Connector",
					tag = "bg-shift-400",
				}),
			})
			else nil,
	})
end

return StepActivityRow