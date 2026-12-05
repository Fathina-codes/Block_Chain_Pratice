// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

contract PollingSystem {

    struct Poll {
        string title;
        string[] options;
        uint256 endTime;

        mapping(uint256 => uint256) voteCount;
        mapping(address => bool) hasVoted;
    }

    mapping(uint256 => Poll) private polls;
    uint256 public pollCount;

    // Create a new poll
    function createPoll(
        string calldata _title,
        string[] calldata _options,
        uint256 _durationInMinutes
    ) public {
        require(bytes(_title).length > 0, "Title cannot be empty");
        require(_options.length >= 2, "At least two options required");
        require(_durationInMinutes > 0, "Duration must be positive");

        uint256 newPollId = pollCount;
        Poll storage newPoll = polls[newPollId];

        newPoll.title = _title;
        newPoll.endTime = block.timestamp + (_durationInMinutes * 1 minutes);

        for (uint256 i = 0; i < _options.length; i++) {
            newPoll.options.push(_options[i]);
        }

        pollCount++;
    }

    // Vote for an option
    function vote(uint256 _pollId, uint256 _optionIndex) public {
        require(_pollId < pollCount, "Poll does not exist");

        Poll storage currentPoll = polls[_pollId];

        require(block.timestamp < currentPoll.endTime, "Voting period has ended");
        require(!currentPoll.hasVoted[msg.sender], "You have already voted");
        require(_optionIndex < currentPoll.options.length, "Invalid option");

        currentPoll.hasVoted[msg.sender] = true;
        currentPoll.voteCount[_optionIndex]++;
    }

    // Find the winning option after voting ends
    function getWinningOption(uint256 _pollId)
        public
        view
        returns (string memory winningOption, uint256 winningVotes)
    {
        require(_pollId < pollCount, "Poll does not exist");

        Poll storage currentPoll = polls[_pollId];

        require(block.timestamp >= currentPoll.endTime, "Poll is still active");

        uint256 winningIndex = 0;
        winningVotes = currentPoll.voteCount[0];

        for (uint256 i = 1; i < currentPoll.options.length; i++) {
            if (currentPoll.voteCount[i] > winningVotes) {
                winningVotes = currentPoll.voteCount[i];
                winningIndex = i;
            }
        }

        winningOption = currentPoll.options[winningIndex];
    }

    // Get poll title and end time
    function getPollInfo(uint256 _pollId)
        public
        view
        returns (string memory title, uint256 endTime)
    {
        require(_pollId < pollCount, "Poll does not exist");

        Poll storage currentPoll = polls[_pollId];

        return (currentPoll.title, currentPoll.endTime);
    }

    // Get an option and its vote count
    function getOptionResult(uint256 _pollId, uint256 _optionIndex)
        public
        view
        returns (string memory option, uint256 votes)
    {
        require(_pollId < pollCount, "Poll does not exist");

        Poll storage currentPoll = polls[_pollId];

        require(_optionIndex < currentPoll.options.length, "Invalid option");

        return (
            currentPoll.options[_optionIndex],
            currentPoll.voteCount[_optionIndex]
        );
    }
}