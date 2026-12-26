local WhatsNew = script:FindFirstAncestor("WhatsNew")
local parent = WhatsNew.Parent

local Enums = require(WhatsNew.Enums)
local Foundation = require(parent.Foundation)
local Localization = require(parent.Localization)
local React = require(parent.React)
local GetWhatsNewStore = require(WhatsNew.store.GetWhatsNewStore)
local useWhatsNewRuntimeState = require(WhatsNew.hooks.useWhatsNewRuntimeState)
local WhatsNewTelemetry = require(WhatsNew.telemetry.WhatsNewTelemetry)

local EducationalTooltip = Foundation.EducationalTooltip
local View = Foundation.View
local ButtonVariant = Foundation.Enums.ButtonVariant
local PopoverAlign = Foundation.Enums.PopoverAlign
local PopoverSide = Foundation.Enums.PopoverSide
local useLocalization = Localization.Hooks.useLocalization

local function isRectReady(absoluteSize: Vector2): boolean -- 1 equivalent call inferred from this helper
	return absoluteSize.X > 0 and absoluteSize.Y > 0
end

local function WhatsNewTourtip()
	local whatsNewStore = GetWhatsNewStore()
	local whatsNewRuntimeState = useWhatsNewRuntimeState()
	local currentEntry = whatsNewRuntimeState.currentEntry
	local globalStepIndex = whatsNewRuntimeState.globalStepIndex
	local flag = whatsNewRuntimeState.surface == Enums.WhatsNewSurface.TourTip
		and currentEntry ~= nil
		and globalStepIndex ~= nil

	local ref = React.useRef(nil)
	local ref2 = React.useRef(nil)

	local localization = useLocalization({
		back = "CommonUI.Controls.Action.Back",
		next = "CommonUI.Controls.Action.Next",
		done = "CommonUI.Controls.Action.Done",
	})

	local current = if globalStepIndex ~= nil then globalStepIndex + 1 else 0
	local globalTotalSteps = whatsNewRuntimeState.globalTotalSteps
	local isDisabled = flag and globalStepIndex == 0
	local v = flag and globalTotalSteps <= current

	local anchorRef
	if flag and currentEntry ~= nil then
		anchorRef = whatsNewStore.getAnchorRef(currentEntry.anchorId)
	end

	ref2.current = anchorRef

	local rectReady = anchorRef ~= nil and isRectReady(anchorRef.AbsoluteSize) -- inferred equivalent call

	React.useEffect(function()
		if not flag or currentEntry == nil then
			ref.current = nil
			return
		end
		if ref.current == currentEntry.id then
			return
		end
		ref.current = currentEntry.id
		WhatsNewTelemetry.logTourtipInteraction(
			WhatsNewTelemetry.InteractionType.IMPRESSION,
			currentEntry.id,
			nil,
			whatsNewStore.getRuntimeState()
		)
	end, { flag, currentEntry, whatsNewStore })

	local onActivated = React.useCallback(function()
		if currentEntry == nil then
			return
		end
		whatsNewStore.next()
	end, { whatsNewStore, currentEntry })

	local onActivated2 = React.useCallback(function()
		if currentEntry == nil then
			return
		end
		whatsNewStore.back()
	end, { whatsNewStore, currentEntry })

	local onClose = React.useCallback(function()
		if currentEntry == nil then
			return
		end
		whatsNewStore.completeTour({ earlyDismiss = true })
	end, { whatsNewStore, currentEntry })

	if not flag or currentEntry == nil or globalStepIndex == nil then
		return nil
	end

	if anchorRef == nil or not rectReady then
		return nil
	end

	local flag2 = globalTotalSteps > 1
	local actions = {}
	local steps
	if flag2 then
		table.insert(actions, {
			isDisabled = isDisabled,
			text = localization.back,
			variant = ButtonVariant.Standard,
			onActivated = onActivated2,
			testId = "whats-new-tourtip--action-1",
		})
		table.insert(actions, {
			text = if v then localization.done else localization.next,
			variant = ButtonVariant.Emphasis,
			onActivated = onActivated,
			testId = "whats-new-tourtip--action-2",
		})
		steps = {
			current = current,
			total = globalTotalSteps,
		}
	end

	local text = `{currentEntry.id}-{anchorRef:GetFullName()}`

	return React.createElement(
		View,
		{
			tag = "size-full",
			BackgroundTransparency = 1,
			Active = false,
		},
		{
			[text] = React.createElement(EducationalTooltip, {
				anchorRef = ref2,
				title = currentEntry.title,
				text = currentEntry.text,
				side = currentEntry.side or PopoverSide.Bottom,
				align = currentEntry.align or PopoverAlign.Center,
				isOpen = true,
				hasActions = flag2,
				showSteps = flag2,
				steps = steps,
				onClose = onClose,
				actions = actions,
				testId = "whats-new-tourtip",
			}),
		}
	)
end

return React.memo(WhatsNewTourtip)