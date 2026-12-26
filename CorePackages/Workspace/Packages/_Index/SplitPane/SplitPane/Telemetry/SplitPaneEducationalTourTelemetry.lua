local HttpService = game:GetService("HttpService")

local SplitPane = script:FindFirstAncestor("SplitPane")
local parent = SplitPane.Parent

local TelemetryService = require(parent.MockableProxyServices).TelemetryService
local LoggingProtocol = require(parent.LoggingProtocol)
local Display = require(parent.Display)
local Responsive = require(parent.Responsive)

local _ = {
	Delivered = 1,
	Started = 2,
	StepShown = 3,
	StepAdvanced = 4,
	Skipped = 5,
	Completed = 6,
	Abandoned = 7,
	Interrupted = 8,
	Restarted = 9,
}
local endReason = {
	TooltipHiddenTimeout = 1,
	UserChanged = 2,
	HostUnmounted = 3,
	BreakpointLost = 4,
	DeepLink = 5,
}
local config = { Collapsed = 1, Open = 2 }
local config2 = { Pointer = 1, Touch = 2, Gamepad = 3 }

local event_types = {
	"delivered",
	"started",
	"step_shown",
	"step_advanced",
	"skipped",
	"completed",
	"abandoned",
	"interrupted",
	"restarted",
}
local by_end_reason = {
	[endReason.TooltipHiddenTimeout] = "tooltip_hidden_timeout",
	[endReason.UserChanged] = "user_changed",
	[endReason.HostUnmounted] = "host_unmounted",
	[endReason.BreakpointLost] = "breakpoint_lost",
	[endReason.DeepLink] = "deep_link",
}

local v = {
	eventName = "splitPaneTourEvent",
	backends = { LoggingProtocol.TelemetryBackends.EventIngest },

	throttlingPercentage = game:DefineFastInt("SplitPaneTourEventTelemetryThrottleHundredthsPercent", 10000),
	lastUpdated = { 2026, 10, 13 },
	description = "Split Pane educational tour lifecycle, from delivery through its ending.",
}
local v2 = {
	eventName = "SplitPane_TourEvent",
	backends = { LoggingProtocol.TelemetryBackends.Counter },
	lastUpdated = { 2026, 10, 13 },
	description = "Split Pane educational tour lifecycle events by type and end reason.",
}
local standardizedFields = { Enum.TelemetryStandardizedField.AddOsInfo }

local run

local function getInputMode(): number
	local preferredInputType = Responsive.GetInputModeStore(false).getPreferredInputType(false)
	if preferredInputType == Responsive.Input.Directional then
		return 3
	elseif preferredInputType == Responsive.Input.Touch then
		return 2
	end
	return 1
end

local function getPaneState(flag: boolean): number
	return if flag then 1 else 2
end

local function getOrCreateRun() -- 4 equivalent calls inferred from this helper
	if run == nil then
		run = { id = HttpService:GenerateGUID(false), hasStarted = false, didTourOpenPane = false }
	end
	return run
end

local function log(event_type: number, p)
	local run = getOrCreateRun() -- inferred equivalent call
	local displayStore = Display.GetDisplayStore(false)
	local platformScale = displayStore.getPlatformScale(false)
	local clone = table.clone(p)
	clone.tour_run_id = run.id
	clone.event_type = event_type
	local preferredInputType = Responsive.GetInputModeStore(false).getPreferredInputType(false)
	local input_mode
	if preferredInputType == Responsive.Input.Directional then
		input_mode = config2.Gamepad
	elseif preferredInputType == Responsive.Input.Touch then
		input_mode = config2.Touch
	else
		input_mode = config2.Pointer
	end

	clone.input_mode = input_mode
	clone.start_pane_state = run.startPaneState
	clone.viewport_width = math.round(displayStore.getDesignSpaceViewportWidth(false))
	clone.viewport_height = math.round(
		displayStore.getViewportSize(false).Y / (if platformScale and platformScale > 0 then platformScale else 1)
	)

	TelemetryService:LogEvent(v, {
		standardizedFields = standardizedFields,
		customFields = clone,
	})
	TelemetryService:LogCounter(v2, {
		customFields = {
			event_type = event_types[event_type],
			end_reason = if p.end_reason ~= nil then by_end_reason[p.end_reason] else "none",
		},
	}, 1)
end

local function getStepDurationMs(): number? -- 2 equivalent calls inferred from this helper
	local stepShownAt = if run ~= nil then run.stepShownAt else nil
	return if stepShownAt ~= nil then math.round((os.clock() - stepShownAt) * 1000) else nil
end

local SplitPaneEducationalTourTelemetry = { EndReason = endReason }

function SplitPaneEducationalTourTelemetry.logDelivered(total_steps: number)
	if run ~= nil and run.hasStarted then
		return
	end
	run = nil
	log(1, { total_steps = total_steps })
end

function SplitPaneEducationalTourTelemetry.logStepShown(step_index: number, total_steps: number, flag: boolean)
	local run = getOrCreateRun() -- inferred equivalent call
	if step_index == 1 and not run.hasStarted then
		run.hasStarted = true
		local startPaneState = if flag then config.Collapsed else config.Open

		run.startPaneState = startPaneState
		log(2, { step_index = step_index, total_steps = total_steps })
	elseif step_index == 1 and run.interruptedAtStep ~= nil then
		log(9, {
			step_index = step_index,
			total_steps = total_steps,
			interrupted_at_step = run.interruptedAtStep,
		})
	end
	run.interruptedAtStep = nil
	run.stepShownAt = os.clock()
	log(3, { step_index = step_index, total_steps = total_steps })
end

function SplitPaneEducationalTourTelemetry.logStepAdvanced(step_index: number, total_steps: number, flag: boolean)
	if flag then
		getOrCreateRun().didTourOpenPane = true -- inferred equivalent call
	end
	log(4, {
		step_index = step_index,
		total_steps = total_steps,
		step_duration_ms = getStepDurationMs(), -- inferred equivalent call
	})
end

function SplitPaneEducationalTourTelemetry.logInterrupted(p: number, total_steps: number)
	if run == nil or not run.hasStarted then
		return
	end
	local currentRun = run
	currentRun.interruptedAtStep = p
	currentRun.stepShownAt = nil
	log(8, { step_index = p, total_steps = total_steps, interrupted_at_step = p })
end

function SplitPaneEducationalTourTelemetry.logUserEnded(
	flag: boolean,
	step_index: number,
	total_steps: number,
	flag2: boolean
)
	log(if flag then 6 else 5, {
		step_index = step_index,
		total_steps = total_steps,
		step_duration_ms = getStepDurationMs(), -- inferred equivalent call
		end_pane_state = if flag2 then config.Collapsed else config.Open,
		did_tour_open_pane = getOrCreateRun().didTourOpenPane, -- inferred equivalent call
	})
	run = nil
end

function SplitPaneEducationalTourTelemetry.logAbandoned(
	end_reason: number,
	p: number,
	total_steps: number,
	flag: boolean
)
	if run == nil then
		return
	end

	log(7, {
		step_index = if p > 0 then p else nil,
		total_steps = total_steps,
		end_pane_state = if flag then config.Collapsed else config.Open,
		end_reason = end_reason,
		did_tour_open_pane = run.didTourOpenPane,
		interrupted_at_step = run.interruptedAtStep,
	})
	run = nil
end

return SplitPaneEducationalTourTelemetry