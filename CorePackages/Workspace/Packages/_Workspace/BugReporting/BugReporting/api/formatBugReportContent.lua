local BugReporterTypes = require(script.Parent.Parent.BugReporterTypes)

local FFlagBugReportOmitMetadataFields = require(script.Parent.Parent.Flags.FFlagBugReportOmitMetadataFields)
local FFlagBugReportOmitUserId = require(script.Parent.Parent.Flags.FFlagBugReportOmitUserId)
local FFlagBugReportOmitUserName = require(script.Parent.Parent.Flags.FFlagBugReportOmitUserName)
local FFlagBugReportOmitLocale = require(script.Parent.Parent.Flags.FFlagBugReportOmitLocale)

local function formatBugReportContent(data, p: number)
	local description = data.description or ""
	local text = p < #description and "..." or ""
	local title = string.sub(description, 1, p) .. text

	if FFlagBugReportOmitMetadataFields then
		local list = {
			description,
			"\n",
			"*Metadata:*",
		}
		if not FFlagBugReportOmitUserId then
			table.insert(list, `- User ID: {data.userId}`)
		end
		if not FFlagBugReportOmitUserName then
			table.insert(list, `- User Name: {data.userDisplayName}`)
		end
		table.insert(list, `- Screen: {data.additionalInfo.screen}`)
		if not FFlagBugReportOmitLocale then
			table.insert(list, `- Locale: {data.additionalInfo.locale}`)
		end

		for _, v in {
			`- Client Channel: {data.additionalInfo.clientChannel}`,
			`- CoreScript Version: {data.additionalInfo.coreScriptVersion}`,
			`- Manufacturer: {data.systemInfo.manufacturer}`,
			`- Device Name: {data.systemInfo.deviceName}`,
			`- OS: {data.systemInfo.baseOs}`,
			`- System Version: {data.systemInfo.systemVersion}`,
			`- App Version: {data.systemInfo.appVersion}`,
			`- Network Type: {data.systemInfo.networkType}`,
			"\n\n",
			data.logUrl and `[Backtrace Device Log|{data.logUrl}]` or "",
		} do
			table.insert(list, v)
		end

		return {
			title = title,
			description = table.concat(list, "\n"),
		}
	end

	local description2 = table.concat({
		description,
		"\n",
		"*Metadata:*",
		`- User ID: {data.userId}`,
		`- User Name: {data.userDisplayName}`,
		`- Screen: {data.additionalInfo.screen}`,
		`- Locale: {data.additionalInfo.locale}`,
		`- Client Channel: {data.additionalInfo.clientChannel}`,
		`- CoreScript Version: {data.additionalInfo.coreScriptVersion}`,
		`- Manufacturer: {data.systemInfo.manufacturer}`,
		`- Device Name: {data.systemInfo.deviceName}`,
		`- OS: {data.systemInfo.baseOs}`,
		`- System Version: {data.systemInfo.systemVersion}`,
		`- App Version: {data.systemInfo.appVersion}`,
		`- Network Type: {data.systemInfo.networkType}`,
		"\n\n",
		data.logUrl and `[Backtrace Device Log|{data.logUrl}]` or "",
	}, "\n")

	return {
		title = title,
		description = description2,
	}
end

return formatBugReportContent