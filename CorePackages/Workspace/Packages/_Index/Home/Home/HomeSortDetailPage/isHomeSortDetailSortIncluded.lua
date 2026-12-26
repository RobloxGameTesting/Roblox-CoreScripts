local Home = script:FindFirstAncestor("Home")
local parent = Home.Parent

local FFlagLuaAppSduiHomePageSupport = require(parent.SharedFlags).FFlagLuaAppSduiHomePageSupport

local defineFastString = game:DefineFastString(
	"SduiHomeSortDetailExcludedTopicIds",
	"100000000, 300000000, 600000000, 100000010"
)

local defineFastString2 = game:DefineFastString("SduiHomeSortDetailSupportedInputDataTypes", "experience_carousel")

local set = {}
local set2 = {}
if FFlagLuaAppSduiHomePageSupport then
	for match in defineFastString:gmatch("([^,%s]+)") do
		set[match] = true
	end
	for match in defineFastString2:gmatch("([^,%s]+)") do
		set2[match] = true
	end
end

local function isHomeSortDetailSortIncluded(a, b): boolean
	return a ~= nil and b ~= nil and set[tostring(a)] ~= true and set2[tostring(b)] == true
end

return isHomeSortDetailSortIncluded