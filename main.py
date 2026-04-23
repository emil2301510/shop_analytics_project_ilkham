import pandas as pd
from sqlalchemy import create_engine
from sqlalchemy.engine import URL
import matplotlib.pyplot as plt
import matplotlib.gridspec as gridspec

# Подключение — заменить пароль
connection_url = URL.create(
    drivername="postgresql+psycopg2",
    username="postgres",
    password="pol230109",
    host="localhost",
    port=5432,
    database="worktime_analytics"
)
engine = create_engine(connection_url)

# ===== АНАЛИТИКА 1: Ежедневные рабочие часы =====
df = pd.read_sql("""
    SELECT work_date,
           SUM(hours_worked) AS total_hours,
           SUM(overtime_hours) AS overtime
    FROM time_logs
    GROUP BY work_date ORDER BY work_date
""", engine)
df['work_date'] = pd.to_datetime(df['work_date'])
df.set_index('work_date', inplace=True)

daily_hours = df['total_hours']
rolling_7d = daily_hours.rolling(7).mean().fillna(0)
cumulative = daily_hours.cumsum()

print("=== 1. Ежедневные часы (последние 5 дней) ===")
print(daily_hours.tail(5))

# ===== АНАЛИТИКА 2: % изменение =====
pct = daily_hours.pct_change().fillna(0) * 100
print("\n=== 2. % изменение рабочих часов ===")
print(pct.tail(5).round(2))

# ===== АНАЛИТИКА 3: Сводная по месяцам =====
df['month'] = df.index.to_period('M')
pivot = df.groupby('month')['total_hours'].sum()
print("\n=== 3. Часы по месяцам ===")
print(pivot)

# ===== АНАЛИТИКА 4: Топ сотрудников =====
df_emp = pd.read_sql("""
    SELECT e.full_name, d.name AS department,
           ROUND(SUM(t.hours_worked)::numeric,2) AS total_hours,
           ROUND(SUM(t.overtime_hours)::numeric,2) AS overtime
    FROM employees e
    JOIN departments d ON e.department_id = d.department_id
    JOIN time_logs t ON e.employee_id = t.employee_id
    GROUP BY e.full_name, d.name
    ORDER BY total_hours DESC
""", engine)
print("\n=== 4. Топ сотрудников по часам ===")
print(df_emp.head(5))

# ===== АНАЛИТИКА 5: Типы заявок =====
df_leave = pd.read_sql("""
    SELECT leave_type, COUNT(*) AS count,
           SUM(days_count) AS total_days
    FROM leave_requests
    GROUP BY leave_type
""", engine)
print("\n=== 5. Статистика заявок ===")
print(df_leave)

# ===== ВИЗУАЛИЗАЦИЯ: 5 ГРАФИКОВ =====
fig = plt.figure(figsize=(18, 14))
fig.suptitle('Аналитика Рабочего Времени 2026', fontsize=18,
             fontweight='bold', color='white')
fig.patch.set_facecolor('#0d1117')
gs = gridspec.GridSpec(3, 2, figure=fig, hspace=0.45, wspace=0.35)

ax1 = fig.add_subplot(gs[0, :])
ax2 = fig.add_subplot(gs[1, 0])
ax3 = fig.add_subplot(gs[1, 1])
ax4 = fig.add_subplot(gs[2, 0])
ax5 = fig.add_subplot(gs[2, 1])

for ax in [ax1, ax2, ax3, ax4, ax5]:
    ax.set_facecolor('#161b22')
    ax.tick_params(colors='white')
    ax.xaxis.label.set_color('white')
    ax.yaxis.label.set_color('white')
    ax.title.set_color('white')
    for spine in ax.spines.values():
        spine.set_edgecolor('#30363d')

# График 1: Line Chart — рабочие часы + тренд
ax1.bar(daily_hours.index, daily_hours.values,
        color='#1f6feb', alpha=0.5, label='Часов в день')
ax1.plot(rolling_7d.index, rolling_7d.values,
         color='#f78166', linewidth=2.5, label='Тренд (7 дней)')
ax1.set_title('Динамика рабочих часов (2026)')
ax1.set_xlabel('Дата')
ax1.set_ylabel('Часов')
ax1.legend(facecolor='#161b22', labelcolor='white')

# График 2: Bar Chart — топ сотрудников
colors = ['#f78166','#d2a8ff','#79c0ff','#56d364',
          '#ffa657','#ff7b72','#a5d6ff','#7ee787',
          '#e3b341','#58a6ff']
ax2.barh(df_emp['full_name'].head(8),
         df_emp['total_hours'].head(8), color=colors)
ax2.set_title('Топ сотрудников по рабочим часам')
ax2.set_xlabel('Часов')
ax2.invert_yaxis()

# График 3: Pie Chart — типы заявок
ax3.pie(df_leave['count'], labels=df_leave['leave_type'],
        autopct='%1.1f%%',
        colors=['#56d364','#f78166','#79c0ff','#ffa657'],
        textprops={'color': 'white'})
ax3.set_title('Типы заявок на отсутствие')

# График 4: Bar Chart — переработки по сотрудникам
ax4.bar(df_emp['full_name'].head(8),
        df_emp['overtime'].head(8), color='#f78166')
ax4.set_title('Переработки по сотрудникам')
ax4.set_xlabel('Сотрудник')
ax4.set_ylabel('Часов переработки')
ax4.tick_params(axis='x', rotation=45)

# График 5: Line Chart — накопительные часы
ax5.plot(cumulative.index, cumulative.values,
         color='#56d364', linewidth=2)
ax5.fill_between(cumulative.index, cumulative.values,
                 alpha=0.3, color='#56d364')
ax5.set_title('Накопительные рабочие часы 2026')
ax5.set_xlabel('Дата')
ax5.set_ylabel('Часов')

plt.savefig('dashboard.png', dpi=150,
            bbox_inches='tight', facecolor='#0d1117')
plt.show()
print("\n✅ График сохранён как dashboard.png")