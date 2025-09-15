import { buildModule } from "@nomicfoundation/hardhat-ignition/modules";

export default buildModule("MultiSigmodule", (m) => {

  const gameTokenName = "BLT_Game";
  const gameTokenSymbol = "BLTG";
  const MultiSig = m.contract("MultiSig",[gameTokenName, gameTokenSymbol]);


  return { MultiSig };
});
