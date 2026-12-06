// SPDX-License-Identifier: GPL-3.0

pragma solidity >=0.8.2 <0.9.0;

import {FreelancerProfile,EmployerProfile,CreateJobListingInput,JobListing} from "./types/DeworkTypes.sol";

contract Dework {
    uint256 connectFee;
    address public initialOwner;

    FreelancerProfile[] public freelancerProfiles;
    EmployerProfile[] public employerProfiles;

    mapping(uint256=>address) public freelancerIdToAddress;
    mapping(uint256=>address) public employerIdToAddress;

    event FreelancerProfileRegistered(uint256 freelancerId,address caller);
    event EmployerProfileRegistered(uint256 employerId,address caller);

    error Dework_IncorrectJobCreationFee(uint256 expectedFee,uint256 actualFee);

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
        freelancerIdToAddress[freelancerId] = msg.sender;

        emit FreelancerProfileRegistered(freelancerId,msg.sender);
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
            isHiring: false,
            jobListing: new JobListing[](0)
        });

        employerProfiles.push(employerProfile);
        employerIdToAddress[employerId] = msg.sender;

        emit EmployerProfileRegistered(employerId,msg.sender);
    }

    function getCreatedJobList(uint256 employerId) public view returns(uint256){
        return employerProfiles[employerId].jobListing.length;
    }

    function _getEmployerProfile(uint256 employerId) internal view returns(EmployerProfile storage){
        return employerProfiles[employerId];
    }

    function createJobListing(
        uint256 employerId,
        CreateJobListingInput calldata jobListingInput
        ) external payable {
            uint256 fixedPriceForJob = jobListingInput.fixedPriceInWei;
            if(msg.value != fixedPriceForJob){
                revert Dework_IncorrectJobCreationFee(fixedPriceForJob,msg.value);
            }

            EmployerProfile storage employerProfile = _getEmployerProfile(employerId);
            uint256 jobId = getCreatedJobList(employerId);
            JobListing memory newJob = JobListing({
                id:jobId,
                title:jobListingInput.title,
                description:jobListingInput.jobDescription,
                deadlineTimestamp:jobListingInput.deadline,
                isOpen:true,
                fixedPriceInWei:jobListingInput.fixedPriceInWei,
                hiredFreelancerId:0,
                hasHiredFreelancer:false,
                isPaid:false
            });

            employerProfile.jobListing.push(newJob);
        }
}
