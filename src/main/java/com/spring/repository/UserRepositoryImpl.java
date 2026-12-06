package com.spring.repository;

import com.spring.entity.PasswordResetTokenEntity;
import com.spring.entity.UserEntity;
import org.hibernate.Session;
import org.hibernate.SessionFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Repository;

import java.time.LocalDateTime;

@Repository
public class UserRepositoryImpl implements UserRepository {

	@Autowired
	private SessionFactory sessionFactory;

	private Session currentSession() {
		return sessionFactory.getCurrentSession();
	}

	@Override
	public void save(UserEntity user) {
		currentSession().save(user);
	}

	@Override
	public void update(UserEntity user) {
		currentSession().update(user);
	}

	@Override
	public UserEntity findById(Integer id) {
		return currentSession().get(UserEntity.class, id);
	}

	@Override
	public UserEntity findByEmail(String email) {
		return currentSession().createQuery("FROM UserEntity u WHERE lower(u.email) = :email", UserEntity.class)
				.setParameter("email", email.toLowerCase().trim()).uniqueResult();
	}

	@Override
	public void saveResetToken(PasswordResetTokenEntity token) {
		currentSession().saveOrUpdate(token);
	}

	@Override
	public PasswordResetTokenEntity findLatestValidToken(Integer userId) {
		return currentSession().createQuery(
				"FROM PasswordResetTokenEntity t WHERE t.user.id = :userId AND t.used = false AND t.expiresAt > :now ORDER BY t.createdAt DESC",
				PasswordResetTokenEntity.class).setParameter("userId", userId).setParameter("now", LocalDateTime.now())
				.setMaxResults(1).uniqueResult();
	}
}
