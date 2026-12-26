local UniversalAppGetPolicy = require(script.Parent.UniversalAppGetPolicy)
local makeUseAppPolicy = require(script.Parent.makeUseAppPolicy)

local useAppPolicy = makeUseAppPolicy(UniversalAppGetPolicy)

return useAppPolicy