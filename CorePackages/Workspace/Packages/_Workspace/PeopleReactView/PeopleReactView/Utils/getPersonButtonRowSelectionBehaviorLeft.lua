return function(a: boolean, b: boolean)
	if a or b then
		return Enum.SelectionBehavior.Escape
	end

	return Enum.SelectionBehavior.Stop
end