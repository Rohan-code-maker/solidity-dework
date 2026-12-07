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
    error Dewrok_JobClosed(uint256 jobId);
    error Dework_UnauthorizedEmployer(uint256 employerId,address caller);
    error Dework_UnauthorizedFreelancer(uint256 freelancerId,address caller);
    error Dework_InvalidJobId(uint256 employerId,uint256 jobId);

    constructor(address _initialOwner) {
        initialOwner = _initialOwner;
    }

    modifier onlyAuthorizedEmployer(uint256 employerId){
        address employer = employerIdToAddress[employerId];
        if(employer != msg.sender || employer == address(0)){
            revert Dework_UnauthorizedEmployer(employerId,msg.sender);
        }
        _;
    }

    modifier validateFreelancer(uint256 freelancerId){
        if(freelancerId >= getNumberOfRegisteredFreelancers() || freelancerIdToAddress[freelancerId] == address(0)){
            revert Dework_UnauthorizedFreelancer(freelancerId,msg.sender);
        }
        _;
    }

    modifier validateJob(uint256 employerId,uint256 jobId){
        if(jobId >= getNumberOfCreatedJobList(employerId)){
            revert Dework_InvalidJobId(employerId,jobId);
        }
        _;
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

    function getNumberOfCreatedJobList(uint256 employerId) public view returns(uint256){
        return employerProfiles[employerId].jobListing.length;
    }

    function _getEmployerProfile(uint256 employerId) internal view returns(EmployerProfile storage){
        return employerProfiles[employerId];
    }

    function createJobListing(
        uint256 employerId,
        CreateJobListingInput calldata jobListingInput
        ) external payable onlyAuthorizedEmployer(employerId){
            uint256 fixedPriceForJob = jobListingInput.fixedPriceInWei;
            if(msg.value != fixedPriceForJob){
                revert Dework_IncorrectJobCreationFee(fixedPriceForJob,msg.value);
            }

            EmployerProfile storage employerProfile = _getEmployerProfile(employerId);
            uint256 jobId = getNumberOfCreatedJobList(employerId);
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
    
    function _requireJobIsOpen(JobListing memory job) internal pure{
        if(job.isOpen != true){
            revert Dewrok_JobClosed(job.id);
        }
    }

    function _getJob(uint256 employerId,uint256 jobId) internal view returns(JobListing storage){
        return employerProfiles[employerId].jobListing[jobId];
    }

    function getJobList(uint256 employerId) external view returns(JobListing[] memory){
        return employerProfiles[employerId].jobListing;
    }

    function hireFreelancer(uint256 employerId,uint256 freelancerId,uint256 jobId) public onlyAuthorizedEmployer(employerId) validateFreelancer(freelancerId) validateJob(employerId,jobId){
        
        JobListing storage job = _getJob(employerId,jobId);
        _requireJobIsOpen(job);
        job.hiredFreelancerId = freelancerId;
        job.hasHiredFreelancer = true;
        job.isOpen = false;
    }

}
