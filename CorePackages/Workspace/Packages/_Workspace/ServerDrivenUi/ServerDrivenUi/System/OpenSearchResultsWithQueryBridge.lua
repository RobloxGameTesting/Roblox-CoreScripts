local ServerDrivenUi = script:FindFirstAncestor("ServerDrivenUi")
local parent = ServerDrivenUi.Parent

local AppCommonLib = require(parent.AppCommonLib)
local Signal = AppCommonLib.Signal
local FFlagLuaAppSduiSearchAutocomplete = require(parent.SharedFlags).FFlagLuaAppSduiSearchAutocomplete

local signal = Signal.new()

local list = {}

local function run(p: string, p2: string, flag: boolean?, p3: string?)
	if FFlagLuaAppSduiSearchAutocomplete then
		if flag and p3 then
			for i = #list, 1, -1 do
				if list[i].confirmSearch(p, p3) then
					return
				end
			end
		end
		signal:fire(p, p2, flag == true, p3)
	else
		signal:fire(p, p2)
	end
end

local function connect(callback)
	return signal:connect(callback)
end

local function connectAutocompleteHost(confirmSearch, suggestionClicked)
	local v = { confirmSearch = confirmSearch, suggestionClicked = suggestionClicked }
	table.insert(list, v)
	return {
		disconnect = function(_)
			local index = table.find(list, v)
			if index then
				table.remove(list, index)
			end
		end,
	}
end

local function runSuggestionClicked(p: string, p2: string, p3: string, p4: number)
	for i = #list, 1, -1 do
		local suggestionClicked = list[i].suggestionClicked
		if suggestionClicked and suggestionClicked(p, p2, p3, p4) then
			return
		end
	end
end

return {
	run = run,
	connect = connect,
	connectAutocompleteHost = if FFlagLuaAppSduiSearchAutocomplete then connectAutocompleteHost else nil,
	runSuggestionClicked = if FFlagLuaAppSduiSearchAutocomplete then runSuggestionClicked else nil,
}