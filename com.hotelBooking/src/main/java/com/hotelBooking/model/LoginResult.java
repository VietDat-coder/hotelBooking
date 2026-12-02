package com.hotelBooking.model;

public final class LoginResult {

	public enum Status {
		AUTHENTICATED, INVALID_CREDENTIALS, INVALID_PASSWORD_HASH, DATABASE_ERROR
	}

	private final Status status;
	private final User user;

	private LoginResult(Status status, User user) {
		this.status = status;
		this.user = user;
	}

	public static LoginResult authenticated(User user) {
		return new LoginResult(Status.AUTHENTICATED, user);
	}

	public static LoginResult failed(Status status) {
		if (status == Status.AUTHENTICATED) {
			throw new IllegalArgumentException("Authenticated results require a user.");
		}
		return new LoginResult(status, null);
	}

	public Status getStatus() {
		return status;
	}

	public User getUser() {
		return user;
	}
}
