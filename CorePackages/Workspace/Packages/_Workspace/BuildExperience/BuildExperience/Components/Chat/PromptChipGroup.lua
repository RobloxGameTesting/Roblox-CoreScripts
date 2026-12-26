local BuildExperience = script:FindFirstAncestor("BuildExperience")
local parent = BuildExperience.Parent

local Foundation = require(parent.Foundation)
local React = require(parent.React)

local AnimatedChipGroupContainer = require(script.Parent.AnimatedChipGroup.AnimatedChipGroupContainer)
local chatTypes = require(BuildExperience.Chat.chatTypes)

local FFlagBuildExperienceFTUXChipExhaustedTelemetry = require(BuildExperience.Flags.FFlagBuildExperienceFTUXChipExhaustedTelemetry)

local FIntBuildExperienceFTUXChipExhaustedThresholdPx = require(BuildExperience.Flags.FIntBuildExperienceFTUXChipExhaustedThresholdPx)

local FFlagBuildExperienceFTUXChipLoadInAnimation = require(BuildExperience.Flags.FFlagBuildExperienceFTUXChipLoadInAnimation)
local FFlagBuildFTUXChipInfiniteScroll = require(BuildExperience.Flags.FFlagBuildFTUXChipInfiniteScroll)
local FFlagBuildFTUXChipFullBleed = require(BuildExperience.Flags.FFlagBuildFTUXChipFullBleed)

local ChipGroup = Foundation.ChipGroup
local ChipGroupVariant = Foundation.Enums.ChipGroupVariant
local ChipSize = Foundation.Enums.ChipSize
local IconName = Foundation.Enums.IconName
local Radius = Foundation.Enums.Radius
local Skeleton = Foundation.Skeleton
local View = Foundation.View
local useTokens = Foundation.Hooks.useTokens

local function getIconName(promptChip) -- 1 equivalent call inferred from this helper
	if promptChip.value == "2D" then
		return IconName.SquareCheck
	elseif promptChip.value == "3D" then
		return IconName.CubeVertexes
	end
	return IconName.PlusLarge
end

local function useChipExhaustionListener(props)
	local ref = React.useRef(nil)
	local ref2 = React.useRef(false)
	local ref3 = React.useRef(false)
	local ref4 = React.useRef(props.promptChips)

	React.useEffect(function()
		if ref4.current ~= props.promptChips then
			ref2.current = false
			ref3.current = false
		end
		ref4.current = props.promptChips
	end, { props.promptChips })

	React.useEffect(function()
		local onExhausted = props.onExhausted
		if onExhausted == nil then
			return
		end

		local current = ref.current
		if current == nil then
			return
		end

		local scrollingFrame = current:FindFirstChildWhichIsA("ScrollingFrame", true)
		if scrollingFrame == nil then
			return
		end

		local function checkExhaustion()
			if FFlagBuildFTUXChipInfiniteScroll and (props.isLoading or #props.promptChips == 0 or ref3.current) then
				return
			end
			local dx = scrollingFrame.AbsoluteCanvasSize.X - scrollingFrame.AbsoluteWindowSize.X

			if
				(
					dx > 0 and scrollingFrame.CanvasPosition.X >= dx - FIntBuildExperienceFTUXChipExhaustedThresholdPx
					or FFlagBuildFTUXChipInfiniteScroll and scrollingFrame.AbsoluteWindowSize.X > 0 and dx <= 0
				)
				and not ref2.current
			then
				ref2.current = true
				local promptChips = props.promptChips
				onExhausted(function(flag)
					if FFlagBuildFTUXChipInfiniteScroll and not flag and ref4.current == promptChips then
						ref2.current = false
						ref3.current = true
					end
				end)
			end
		end
		local canvasPositionChangedConnection = scrollingFrame:GetPropertyChangedSignal("CanvasPosition")
			:Connect(function()
				if ref3.current then
					local dx = scrollingFrame.AbsoluteCanvasSize.X - scrollingFrame.AbsoluteWindowSize.X

					if
						dx > 0
						and scrollingFrame.CanvasPosition.X < dx - FIntBuildExperienceFTUXChipExhaustedThresholdPx
					then
						ref3.current = false
					end
					return
				end
				checkExhaustion()
			end)

		local absoluteCanvasSizeChangedConnection = if FFlagBuildFTUXChipInfiniteScroll
			then scrollingFrame:GetPropertyChangedSignal("AbsoluteCanvasSize"):Connect(checkExhaustion)
			else nil

		local absoluteWindowSizeChangedConnection = if FFlagBuildFTUXChipInfiniteScroll
			then scrollingFrame:GetPropertyChangedSignal("AbsoluteWindowSize"):Connect(checkExhaustion)
			else nil

		if FFlagBuildFTUXChipInfiniteScroll then
			checkExhaustion()
		end
		return function()
			canvasPositionChangedConnection:Disconnect()
			if absoluteCanvasSizeChangedConnection then
				absoluteCanvasSizeChangedConnection:Disconnect()
			end
			if absoluteWindowSizeChangedConnection then
				absoluteWindowSizeChangedConnection:Disconnect()
			end
		end
	end, { props.onExhausted, props.promptChips, props.isLoading })

	return ref
end

local function PromptChipGroup(props)
	local tokens = useTokens()

	local chipGroupRef
	if FFlagBuildExperienceFTUXChipExhaustedTelemetry or FFlagBuildFTUXChipInfiniteScroll then
		chipGroupRef = useChipExhaustionListener(props)
	end

	local chips = {}
	for k, promptChip in props.promptChips do
		local onActivated = props.onActivated
		chips[k] = {
			text = promptChip.value,
			leading = getIconName(promptChip), -- inferred equivalent call
			onActivated = if onActivated ~= nil
				then function()
					onActivated(promptChip)
				end
				else nil,
		}
	end

	local children = {}
	if props.isLoading and not FFlagBuildFTUXChipInfiniteScroll then
		for i = 1, 3 do
			children[`Skeleton{i}`] = React.createElement(Skeleton, {
				LayoutOrder = i,
				radius = Radius.Circle,
				Size = UDim2.fromOffset(tokens.Size.Size_2800, tokens.Size.Size_800),
				testId = `PromptChipGroup.Skeleton{i}`,
			})
		end
	end

	return React.createElement(
		View,
		{
			LayoutOrder = props.LayoutOrder,
			tag = FFlagBuildFTUXChipFullBleed and "col size-full-0 auto-y padding-bottom-large padding-top-small"
				or "col size-full-0 auto-y padding-bottom-large padding-top-small clip",
			testId = "PromptChipGroup",
		},
		{
			Content = if props.isLoading and not FFlagBuildFTUXChipInfiniteScroll
				then React.createElement(
					View,
					{ tag = "row gap-small size-full-0 auto-y", testId = "PromptChipGroup.Skeletons" },
					children
				)
				elseif (FFlagBuildExperienceFTUXChipLoadInAnimation or FFlagBuildFTUXChipInfiniteScroll) and (#chips > 0 or props.isLoading)
				then React.createElement(AnimatedChipGroupContainer, {
					chips = chips,
					chipGroupRef = chipGroupRef,
					animateChips = FFlagBuildExperienceFTUXChipLoadInAnimation,
					skeletonCount = if props.isLoading
						then (if FFlagBuildFTUXChipInfiniteScroll and #chips > 0 then 1 else 3)
						else 0,
				})
				else React.createElement(ChipGroup, {
					chips = chips,
					size = ChipSize.Medium,
					variant = ChipGroupVariant.Row,
					ref = if FFlagBuildExperienceFTUXChipExhaustedTelemetry or FFlagBuildFTUXChipInfiniteScroll
						then chipGroupRef
						else nil,
					testId = "PromptChipGroup.Chips",
				}),
		}
	)
end

return PromptChipGroup