local bit = bit32 or require'bit'
local band = bit.band

local function permute_fn (self, n)
    self.count = self.count + 1
    if n ~= 1 then
        self:permute(n - 1)
        for i = n - 1, 1, -1 do
            self:swap(n, i)
            self:permute(n - 1)
            self:swap(n, i)
        end
    else
        self.checksum = band((self.checksum * 31) + self.v[1], 65535)
    end
end

return permute_fn
