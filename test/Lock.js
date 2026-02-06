const { expect } = require("chai");
const { loadFixture } = require("@nomicfoundation/hardhat-toolbox/network-helpers");

describe("umerkhan_supplychain", function () {
  async function deployFixture() {
    const [admin, distributor, retailer, customer, extra] = await ethers.getSigners();
    const SupplyChain = await ethers.getContractFactory("umerkhan_supplychain");
    const contract = await SupplyChain.connect(admin).deploy();

    // assign roles for participants the admin wants to use
    await contract.registerParticipant(distributor.address, 2);
    await contract.registerParticipant(retailer.address, 3);
    await contract.registerParticipant(customer.address, 4);

    return { admin, distributor, retailer, customer, contract, extra };
  }

  it("allows admin (manufacturer) to register products", async function () {
    const { admin, contract } = await loadFixture(deployFixture);
    await contract.connect(admin).registerProduct(1, "Widget", "First batch");
    const product = await contract.getProduct(1);
    expect(product.name).to.equal("Widget");
    expect(product.currentOwner).to.equal(admin.address);
    expect(product.status).to.equal(0);
  });

  it("records transfer history through all roles", async function () {
    const { admin, distributor, retailer, customer, contract } = await loadFixture(deployFixture);
    await contract.connect(admin).registerProduct(5, "Vaccine", "Cold chain item");

    await contract.connect(admin).transferProduct(5, distributor.address);
    await contract.connect(distributor).transferProduct(5, retailer.address);
    await contract.connect(retailer).transferProduct(5, customer.address);

    const product = await contract.getProduct(5);
    expect(product.currentOwner).to.equal(customer.address);
    expect(product.status).to.equal(2);

    const history = await contract.getProductHistory(5);
    expect(history.length).to.equal(4);
    expect(history[history.length - 1].owner).to.equal(customer.address);
  });

  it("prevents skipping supply chain stages", async function () {
    const { admin, customer, contract } = await loadFixture(deployFixture);
    await contract.connect(admin).registerParticipant(customer.address, 4);
    await contract.connect(admin).registerProduct(9, "Microchip", "Batch 42");

    await expect(
      contract.connect(admin).transferProduct(9, customer.address)
    ).to.be.revertedWith("Invalid role order");
  });
});
