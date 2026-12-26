return function(state, p)
	if state.SliceCenter then
		local product = state.SliceCenter.Min * p
		local product2 = state.SliceCenter.Max * p
		state.SliceCenter = Rect.new(product, product2)
		state.SliceScale = (state.SliceScale or 1) / p
	end

	return state
end