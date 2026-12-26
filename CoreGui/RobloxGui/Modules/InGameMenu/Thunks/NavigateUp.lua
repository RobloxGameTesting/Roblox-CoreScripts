local Package = script.Parent.Parent
local SetCurrentPage = require(Package.Actions.SetCurrentPage)
local Pages = require(Package.Components.Pages)

return function(object)
	local state = object:getState()
	object:dispatch(SetCurrentPage(Pages.pagesByKey[state.menuPage].parentPage))
end