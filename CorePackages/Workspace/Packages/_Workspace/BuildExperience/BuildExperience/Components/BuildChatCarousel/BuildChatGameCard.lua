local BuildExperience = script:FindFirstAncestor("BuildExperience")
local parent = BuildExperience.Parent

local Foundation = require(parent.Foundation)
local React = require(parent.React)

local BuildChatGameCardVideo = require(script.Parent.BuildChatGameCardVideo)

local Radius = Foundation.Enums.Radius
local Skeleton = Foundation.Skeleton
local View = Foundation.View
local useTokens = Foundation.Hooks.useTokens

local function BuildChatGameCard(props)
	local testId = props.testId or "BuildChatGameCard"
	local videoAssetId = props.videoAssetId
	local state, setState = React.useState(false)
	local tokens = useTokens()

	React.useEffect(function()
		if not props.shouldLoadVideo then
			setState(false)
		end
	end, { props.shouldLoadVideo })

	local onLoaded = React.useCallback(function()
		setState(true)
	end, {})

	local v = props.shouldLoadVideo and videoAssetId ~= nil

	return React.createElement(View, {
		tag = "size-full radius-large clip bg-surface-100",
		testId = testId,
	}, {
		RoundedClip = if v
			then React.createElement("CanvasGroup", {
				BackgroundTransparency = 1,
				Size = UDim2.fromScale(1, 1),
			}, {
				Corner = React.createElement("UICorner", {
					CornerRadius = UDim.new(0, tokens.Radius.Large),
				}),
				Video = React.createElement(BuildChatGameCardVideo, {
					video = `rbxassetid://{videoAssetId}`,
					isPlaying = props.isPlaying,
					onLoaded = onLoaded,
				}),
			})
			else nil,

		LoadingSkeleton = if videoAssetId ~= nil and not state
			then React.createElement(Skeleton, {
				radius = Radius.Large,
				ZIndex = 2,
				testId = `{testId}.LoadingSkeleton`,
			})
			else nil,
	})
end

return BuildChatGameCard