local parent = script.Parent
local Signal = require(parent.AppCommonLib).Signal

return {
	ReloadPage = Signal.new(),
	ReportMutedError = Signal.new(),
}