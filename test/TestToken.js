const { anyValue } = require("@nomicfoundation/hardhat-chai-matchers/withArgs");
const { loadFixture } = require("@nomicfoundation/hardhat-toolbox/network-helpers");
const { expect } = require("chai");
const { ethers } = require("hardhat");
const { string } = require("hardhat/internal/core/params/argumentTypes");

describe("TestToken", function () {

    async function deployTestToken() {
        const INIT_SUPPLY = 1_000_000n * 10n**18n;
        const tokenName = "BullishToken"
        const tokenSymbol = "BT"
        const [signer, otherAccount] = await ethers.getSigners()
        const TestToken = await ethers.getContractFactory("TestToken");
        const testToken = await TestToken.deploy( tokenName, tokenSymbol )

        return {testToken, tokenName, tokenSymbol, signer, otherAccount, INIT_SUPPLY}
    }

    describe("deployment", function (){
        it("Should have the right name", async function(){
            const {testToken, tokenName} = await loadFixture(deployTestToken)
            expect(await testToken.name()).to.equal(tokenName)
        })
        it("Should have the right symbol", async function() {
            const {testToken, tokenSymbol} = await loadFixture(deployTestToken)
            expect(await testToken.symbol()).to.equal(tokenSymbol)
        })
        it("Owner balance after deployment should equal initial supply", async function() {
            const {testToken, signer, INIT_SUPPLY} = await loadFixture(deployTestToken)
            expect(await testToken.balanceOf(signer.address)).to.equal(INIT_SUPPLY)
        })
    })

    describe("minting",function(){

        it("Account balance should equal minted amount", async function(){
            const {testToken, otherAccount} = await loadFixture(deployTestToken)
            const mintAmount = 5
            await testToken.mint(otherAccount.address, mintAmount)
            expect( await testToken.balanceOf(otherAccount) ).to.equal(mintAmount)
        })
        it("Mint should revert with -> mint amount must be greater than 0", async function(){
            const {testToken, otherAccount} = await loadFixture(deployTestToken)
            await expect(testToken.mint(otherAccount.address, 0)).to.revertedWith("mint amount must be greater than 0")
        })
        it("Mint should revert with -> mint to zero address", async function(){
            const {testToken, otherAccount} = await loadFixture(deployTestToken)
            const mintAmount = 5
            await expect( testToken.mint(ethers.ZeroAddress, mintAmount) ).to.revertedWith("mint to zero address")
        })
        it("Mint should revert with -> minting would exceed max supply", async function(){
            const {testToken, otherAccount} = await loadFixture(deployTestToken)
            const mintAmount = 100_000_000n * 10n**18n
            await expect( testToken.mint(otherAccount, mintAmount) ).to.revertedWith("minting would exceed max supply")
        })

        it("Should emit an event on mint", async function(){
            const {testToken, otherAccount} = await loadFixture(deployTestToken)
            const mintAmount=5
            await expect(testToken.mint(otherAccount, mintAmount)).to.emit(testToken,"TokensMinted").withArgs(otherAccount, 5)
        })

    })
})