local bit = bit32 or require'bit'
local band = bit.band

local function queens_fn (self)
    self.free_rows  = {true, true, true, true, true, true, true, true}
    self.free_maxs  = {true, true, true, true, true, true, true, true,
                       true, true, true, true, true, true, true, true}
    self.free_mins  = {true, true, true, true, true, true, true, true,
                       true, true, true, true, true, true, true, true}
    self.queen_rows = {-1,   -1,   -1,   -1,   -1,   -1,   -1,   -1}
    local result = self:place_queen(1)
    self.checksum = band((((self.checksum * 31) + (self.queen_rows[1] - 1)) * 31)
                         + (self.queen_rows[8] - 1), 65535)
    return result
end

return queens_fn
