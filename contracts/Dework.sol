// SPDX-License-Identifier: GPL-3.0

pragma solidity >=0.8.2 <0.9.0;

import {FreelancerProfile,EmployerProfile} from "./types/DeworkTypes.sol";

contract Dework {
    uint256 connectFee;
    address public initialOwner;

    FreelancerProfile[] public freelancerProfiles;
    EmployerProfile[] public employerProfiles;

    constructor(address _initialOwner) {
        initialOwner = _initialOwner;
    }

    function getNumberOfRegisteredFreelancers() public view returns (uint256) {
        return freelancerProfiles.length;
    }
    function getNumberOfRegisteredEmployers() public view returns (uint256) {
        return employerProfiles.length;
    }

    function registerFreeLancerProfile(
        string calldata name,
        uint8 experienceYears,
        uint256 hourlyRate
    ) external  {
        uint256 freelancerId = getNumberOfRegisteredFreelancers();

        FreelancerProfile memory freelancerProfile = FreelancerProfile({
            id: freelancerId,
            name: name,
            wallet: msg.sender,
            experienceYears: experienceYears,
            isAvailableHire: true,
            hourlyRateWei: hourlyRate
        });

        freelancerProfiles.push(freelancerProfile);
    }

    function getFreelancerProfile() public view returns(FreelancerProfile[] memory){
        return freelancerProfiles;
    }

    function registerEmployerProfile(
        string calldata employerName
    ) external  {
        uint256 employerId = getNumberOfRegisteredEmployers();

        EmployerProfile memory employerProfile = EmployerProfile({
            id: employerId,
            name: employerName,
            wallet: msg.sender,
            isHiring: true
        });

        employerProfiles.push(employerProfile);
    }
}
