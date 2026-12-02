# 5 GHz channels on BCM43602 — what the internet already knows

Short version: the missing brcmfmac43602-pcie.clm_blob is not obtainable, but the missing NVRAM board file (brcmfmac43602-pcie.txt) is, and that is what actually unlocks the channels. Our board's NVRAM is still intact on the router, so this is worth trying.
