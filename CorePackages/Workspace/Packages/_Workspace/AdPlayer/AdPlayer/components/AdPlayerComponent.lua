local RunService = game:GetService("RunService")

local AdPlayer = script:FindFirstAncestor("AdPlayer")
local parent = AdPlayer.Parent
local React = require(parent.React)
local Foundation = require(parent.Foundation)
local View = Foundation.View
local StateLayerAffordance = Foundation.Enums.StateLayerAffordance
local useTokens = Foundation.Hooks.useTokens

local AdGuiInteractivity = require(parent.AdGuiInteractivity)
local ReportAdPopup = AdGuiInteractivity.ReportAdPopup
local components = AdPlayer.components
local VideoOverlayComponent = require(components.VideoOverlayComponent)
local ExitConfirmationModalComponent = require(components.ExitConfirmationModalComponent)

local config = table.freeze({
	Loading = 1,
	Paused = 2,
	Playing = 3,
})

local function AdPlayerComponent(props)
	local tokens = useTokens()
	local totalDuration, setTotalDuration = React.useState(0)
	local alpha, setAlpha = React.useBinding(0)
	local enabled, setEnabled = React.useState(false)
	local showReportAdPopup, setShowReportAdPopup = React.useState(false)
	local state, setState = React.useState(config.Loading)
	local ref = React.useRef(nil)
	local ref2 = React.useRef(nil)

	local function dismissParentModals() -- 1 equivalent call inferred from this helper
		setEnabled(false)
		setShowReportAdPopup(false)
	end

	local function dismissModals() -- 1 equivalent call inferred from this helper
		dismissParentModals() -- inferred equivalent call

		local value = ref:getValue()
		if value then
			value.dismissModals()
		end
	end

	React.useEffect(function()
		local value = ref2:getValue()
		if not value.IsLoaded then
			value.Loaded:Wait()
		end

		setState(config.Playing)
		setTotalDuration(value.TimeLength)
		value.Ended:Connect(props.onComplete)

		local renderSteppedConnection = RunService.RenderStepped:Connect(function()
			if value.TimeLength > 0 then
				setAlpha(value.TimePosition / value.TimeLength)
			end
		end)

		props.onVideoFrameLoaded(value)

		return function()
			renderSteppedConnection:Disconnect()
		end
	end, {})

	local parentModalOpen = enabled or showReportAdPopup
	local playing = state == config.Playing and not parentModalOpen

	local testAdDisclaimer
	if RunService:IsStudio() then
		testAdDisclaimer = React.createElement(require(components.TestAdDisclaimerComponent), {
			isEligible = props.isEligible,
		})
	end

	return React.createElement(View, {
		tag = "size-full",
		onActivated = function() end,
		stateLayer = { affordance = StateLayerAffordance.None },

		backgroundStyle = tokens.Color.Extended.Black.Black_100,
	}, {
		videoFrame = React.createElement("VideoFrame", {
			Size = UDim2.fromScale(1, 1),
			Position = UDim2.fromScale(0.5, 0.5),
			AnchorPoint = Vector2.new(0.5, 0.5),
			Video = props.creativeAssetUrl,
			Playing = playing,
			BorderSizePixel = 0,
			Transparency = if enabled then 0.4 else 0,
			ref = ref2,
		}, {
			React.createElement("UIAspectRatioConstraint", {
				AspectRatio = 16 / 9,
				AspectType = Enum.AspectType.FitWithinMaxSize,
			}),
			testAdDisclaimer = testAdDisclaimer,
			confirmExitModal = React.createElement(ExitConfirmationModalComponent, {
				Enabled = enabled,
				onCancel = function()
					setEnabled(false)
				end,
				onConfirm = props.onCancel,
			}),
			reportAdModal = React.createElement(ReportAdPopup, {
				showReportAdPopup = showReportAdPopup,
				onClose = function()
					setShowReportAdPopup(false)
				end,
				onOpen = function()
					setShowReportAdPopup(true)
				end,
				adInfo = props.getReportAdInfo(),
			}),
			videoOverlay = React.createElement(VideoOverlayComponent, {
				ref = ref,
				alpha = alpha,
				totalDuration = totalDuration,
				parentModalOpen = parentModalOpen,
				dismissModals = dismissParentModals,
				parentPaused = not playing,
				showWhyThisAd = props.showWhyThisAd,
				setPaused = function(paused)
					if state ~= config.Loading then
						setState(if paused then config.Paused else config.Playing)
					end
				end,
				showReportAdModal = function()
					setShowReportAdPopup(true)
				end,
				showExitConfirmationModal = function()
					dismissModals() -- inferred equivalent call
					setEnabled(true)
				end,
			}),
		}),
	})
end

return AdPlayerComponent