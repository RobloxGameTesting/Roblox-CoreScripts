local Package = script.Parent.Parent.Parent
local FirstPersonToggleEvent = require(Package.Events.VR.FirstPersonToggleEvent)
local HapticFeedbackEvent = require(Package.Events.VR.HapticFeedbackEvent)
local HapticFeedbackTwiceEvent = require(Package.Events.VR.HapticFeedbackTwiceEvent)
local SoundFeedbackEvent = require(Package.Events.VR.SoundFeedbackEvent)
local JumpEvent = require(Package.Events.VR.JumpEvent)
local MoveToGoalEvent = require(Package.Events.VR.MoveToGoalEvent)
local PerspectiveTooltipEvent = require(Package.Events.VR.PerspectiveTooltipEvent)
local MovementTooltipEvent = require(Package.Events.VR.MovementTooltipEvent)
local LeaveGameIconHighlightEvent = require(Package.Events.VR.LeaveGameIconHighlightEvent)

local PlatformEnum = require(Package.Enums.PlatformEnum)
local FTUXEventTypes = require(Package.Resources.FTUXEventTypes)
local EventType = require(script.Parent.Parent.EventType)

local ftuxEventType = FTUXEventTypes[PlatformEnum.QuestVR]

local VRFTUXEventHandler = { Name = "VRFTUXEventHandler" }

function VRFTUXEventHandler.StartEvent(p, callback)
	if p == ftuxEventType.FirstPersonToggleEvent then
		task.spawn(FirstPersonToggleEvent.StartEvent, callback)
	elseif p == ftuxEventType.MoveToGoalEvent then
		task.spawn(MoveToGoalEvent.StartEvent, callback)
	elseif p == ftuxEventType.JumpEvent then
		task.spawn(JumpEvent.StartEvent, callback)
	elseif p == ftuxEventType.PerspectiveTooltipEvent then
		task.spawn(PerspectiveTooltipEvent.StartEvent)
	elseif p == ftuxEventType.MovementTooltipEvent then
		task.spawn(MovementTooltipEvent.StartEvent)
	elseif p == ftuxEventType.HapticFeedbackEvent then
		task.spawn(HapticFeedbackEvent.StartEvent)
	elseif p == ftuxEventType.SoundFeedbackEvent then
		task.spawn(SoundFeedbackEvent.StartEvent)
	elseif p == ftuxEventType.HapticFeedbackTwiceEvent then
		task.spawn(HapticFeedbackTwiceEvent.StartEvent)
	elseif p == ftuxEventType.LeaveGameIconHighlightEvent then
		task.spawn(LeaveGameIconHighlightEvent.StartEvent)
	else
		warn("Unmapped VRFTUX event type: " .. tostring(p))
	end
end

function VRFTUXEventHandler.StopEvent(p)
	if p == ftuxEventType.FirstPersonToggleEvent then
		task.spawn(FirstPersonToggleEvent.StopEvent)
	elseif p == ftuxEventType.MoveToGoalEvent then
		task.spawn(MoveToGoalEvent.StopEvent)
	elseif p == ftuxEventType.JumpEvent then
		task.spawn(JumpEvent.StopEvent)
	elseif p == ftuxEventType.PerspectiveTooltipEvent then
		task.spawn(PerspectiveTooltipEvent.StopEvent)
	elseif p == ftuxEventType.MovementTooltipEvent then
		task.spawn(MovementTooltipEvent.StopEvent)
	elseif p == ftuxEventType.LeaveGameIconHighlightEvent then
		task.spawn(LeaveGameIconHighlightEvent.StopEvent)
	elseif p == ftuxEventType.HapticFeedbackTwiceEvent then
		return
	elseif p == ftuxEventType.HapticFeedbackEvent then
		return
	elseif p == ftuxEventType.SoundFeedbackEvent then
		return
	else
		warn("Unmapped VRFTUX event type: " .. tostring(p))
	end
end

return VRFTUXEventHandler