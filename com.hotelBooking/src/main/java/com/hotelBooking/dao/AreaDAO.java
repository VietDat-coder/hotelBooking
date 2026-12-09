package com.hotelBooking.dao;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Statement;
import java.sql.Timestamp;
import java.util.ArrayList;
import java.util.List;
import java.util.logging.Level;
import java.util.logging.Logger;

import com.hotelBooking.model.Area;
import com.hotelBooking.util.DBConnection;

/**
 * AreaDAO – danh sách khu vực du lịch (Admin quản lý, dùng trong search filter)
 */
public class AreaDAO {

	private static final Logger LOGGER = Logger.getLogger(AreaDAO.class.getName());

	public List<Area> findAll() {
		List<Area> list = new ArrayList<>();
		String sql = "SELECT a.id, a.name, a.slug, a.province, a.description, a.created_at, "
				+ "(SELECT COUNT(*) FROM hotels h WHERE h.area_id = a.id AND h.status = 'ACTIVE') AS hotel_count "
				+ "FROM areas a ORDER BY a.name ASC";

		try (Connection conn = DBConnection.getConnection();
				PreparedStatement ps = conn.prepareStatement(sql);
				ResultSet rs = ps.executeQuery()) {

			while (rs.next()) {
				Area a = new Area();
				a.setId(rs.getInt("id"));
				a.setName(rs.getString("name"));
				a.setSlug(rs.getString("slug"));
				a.setProvince(rs.getString("province"));
				a.setDescription(rs.getString("description"));
				a.setHotelCount(rs.getInt("hotel_count"));
				Timestamp ts = rs.getTimestamp("created_at");
				if (ts != null) {
					a.setCreatedAt(ts.toLocalDateTime());
				}
				list.add(a);
			}

		} catch (SQLException e) {
			LOGGER.log(Level.SEVERE, "findAll() areas failed", e);
		}
		return list;
	}

	public Area findById(int id) {
		String sql = "SELECT id, name, slug, province, description, created_at FROM areas WHERE id=?";

		try (Connection conn = DBConnection.getConnection(); PreparedStatement ps = conn.prepareStatement(sql)) {

			ps.setInt(1, id);
			try (ResultSet rs = ps.executeQuery()) {
				if (rs.next()) {
					Area a = new Area();
					a.setId(rs.getInt("id"));
					a.setName(rs.getString("name"));
					a.setSlug(rs.getString("slug"));
					a.setProvince(rs.getString("province"));
					a.setDescription(rs.getString("description"));
					return a;
				}
			}

		} catch (SQLException e) {
			LOGGER.log(Level.SEVERE, "findById() id=" + id, e);
		}
		return null;
	}

	public int insert(String name, String slug, String province) {
		String sql = "INSERT INTO areas (name, slug, province) VALUES (?, ?, ?)";

		try (Connection conn = DBConnection.getConnection();
				PreparedStatement ps = conn.prepareStatement(sql, Statement.RETURN_GENERATED_KEYS)) {

			ps.setString(1, name);
			ps.setString(2, slug);
			ps.setString(3, province);
			ps.executeUpdate();
			try (ResultSet rs = ps.getGeneratedKeys()) {
				if (rs.next()) {
					return rs.getInt(1);
				}
			}

		} catch (SQLException e) {
			LOGGER.log(Level.SEVERE, "insert() area thất bại", e);
		}
		return -1;
	}
}
