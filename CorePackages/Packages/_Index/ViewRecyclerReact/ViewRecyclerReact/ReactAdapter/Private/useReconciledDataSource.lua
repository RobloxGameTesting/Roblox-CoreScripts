local FFlagViewRecyclerReact084 = require(script:FindFirstAncestor("ViewRecyclerReact").Flags).FFlagViewRecyclerReact084
local ViewRecyclerReact = script:FindFirstAncestor("ViewRecyclerReact")
local ViewRecycler = require(ViewRecyclerReact.Parent.ViewRecycler)

local DataSource = ViewRecycler.DataSource
local React = require(ViewRecyclerReact.Parent.React)

local function useReconciledDataSource(current, p)
	local result = React.useState(function()
		return DataSource.sequence(if FFlagViewRecyclerReact084 then current or {} else current, p)
	end)
	local ref = React.useRef(nil)
	if ref.current == nil then
		ref.current = table.clone(if FFlagViewRecyclerReact084 then current or {} else current)
	end

	React.useLayoutEffect(function()
		if FFlagViewRecyclerReact084 and (current == nil or p == nil) then
			return
		end

		DataSource.reconcileSnapshot(result, ref.current, current, p)
		ref.current = table.clone(current)
	end, { result, current, p })

	return result
end

return useReconciledDataSource