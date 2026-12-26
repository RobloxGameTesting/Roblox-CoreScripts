local reportDeviceLogs = require(script.reportDeviceLogs)

return {
	reportDeviceLogs = reportDeviceLogs,
	["jest.config"] = script["jest.config"],
}