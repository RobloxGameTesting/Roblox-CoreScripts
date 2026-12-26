local AXPagesTypes = require(script.Parent.AXPagesTypes)

local function new(currentPage, cursor: string?, fetchNextPage)
	return {
		_currentPage = currentPage,
		_cursor = cursor,
		_fetchNextPage = fetchNextPage,
		IsFinished = cursor == nil or cursor == "",

		GetCurrentPage = function(self)
			return self._currentPage
		end,

		AdvanceToNextPageAsync = function(self)
			if self.IsFinished then
				return
			end

			local nextPage = self._fetchNextPage(self._cursor)
			self._currentPage = nextPage.data
			self._cursor = nextPage.nextPageCursor
			self.IsFinished = self._cursor == nil or self._cursor == ""
		end,
	}
end

return { new = new }