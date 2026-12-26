local PageSessionRodux = script:FindFirstAncestor("PageSessionRodux")
local parent = PageSessionRodux.Parent
local RobloxAppEnums = require(parent.RobloxAppEnums)
local AppPage = RobloxAppEnums.AppPage
local makeActionCreator = require(parent.Rodux).makeActionCreator
local mutedError = require(parent.Loggers).mutedError

return makeActionCreator(script.Name, function(page)
	if AppPage[page] == nil then
		mutedError("SetPageSessionTimestamp action expects page to be a valid page type, %s is not in AppPage", page)
	end

	return {
		page = page,
		timestamp = tick(),
	}
end)