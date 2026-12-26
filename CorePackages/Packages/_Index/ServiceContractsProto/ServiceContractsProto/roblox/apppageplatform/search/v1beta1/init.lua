local proto = require(script.Parent.Parent.Parent.Parent.proto)

local search_autocomplete = require(script.search_autocomplete)
local search_results_page = require(script.search_results_page)

return {
	search_autocomplete = search_autocomplete,
	search_results_page = search_results_page,
}