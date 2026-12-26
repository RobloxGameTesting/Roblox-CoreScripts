local Package = script.Parent.Parent
local PlatformEnum = require(Package.Enums.PlatformEnum)
local FTUXEventTypes = require(Package.Resources.FTUXEventTypes)

local ftuxEventType = FTUXEventTypes[PlatformEnum.QuestVR]

return {
	[PlatformEnum.QuestVR] = {
		{
			ftuxEventType.PerspectiveTooltipEvent,
			ftuxEventType.FirstPersonToggleEvent,
			ftuxEventType.HapticFeedbackEvent,
		},
		{
			ftuxEventType.MovementTooltipEvent,
			ftuxEventType.MoveToGoalEvent,
			ftuxEventType.SoundFeedbackEvent,
			ftuxEventType.HapticFeedbackTwiceEvent,
		},
		{
			ftuxEventType.HapticFeedbackEvent,
			ftuxEventType.SoundFeedbackEvent,
		},
		{
			ftuxEventType.SoundFeedbackEvent,
			ftuxEventType.LeaveGameIconHighlightEvent,
		},
	},
}